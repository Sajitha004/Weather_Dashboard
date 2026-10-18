require "net/http"
require "json"

# ForecastFetcher downloads daily weather for one Location from the free
# Open-Meteo forecast API (https://open-meteo.com, no API key needed) and
# saves it as Forecast rows.
#
#   ForecastFetcher.new(location).call   # refresh one location
#   ForecastFetcher.refresh_all          # refresh every location concurrently
#
# It is a plain Ruby "service object": not a model, not a controller, just a
# class with one job. Rails autoloads it because it lives in app/services.
class ForecastFetcher
  # --- Constants (SCREAMING_SNAKE_CASE; .freeze makes them immutable) --------
  ENDPOINT     = URI("https://api.open-meteo.com/v1/forecast").freeze
  DAILY_FIELDS = %w[ temperature_2m_min temperature_2m_max precipitation_sum ].freeze
  PAST_DAYS    = 7   # days of history kept locally
  FUTURE_DAYS  = 7   # forecast horizon in days
  MAX_ATTEMPTS = 3   # network attempts before giving up

  # --- Custom exception hierarchy ---------------------------------------------
  # Callers can rescue ForecastFetcher::Error to catch every failure this class
  # raises, or one subclass to handle a single kind of failure.
  class Error < StandardError; end
  class UnavailableError < Error; end   # network down / server error, even after retrying
  class ResponseError < Error; end      # the API answered, but not with usable data

  # Low-level exceptions that usually mean a temporary network problem, so the
  # request is worth trying again.
  TRANSIENT_ERRORS = [
    Net::OpenTimeout, Net::ReadTimeout, SocketError,
    Errno::ECONNREFUSED, Errno::ECONNRESET, OpenSSL::SSL::SSLError
  ].freeze

  # The default HTTP client is a lambda (an anonymous function stored in a
  # constant). Tests inject a different lambda so no real request is made.
  DEFAULT_CLIENT = lambda do |uri|
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 10) do |http|
      http.get(uri.request_uri)
    end
  end

  attr_reader :location   # generates a public getter method `location`

  # Keyword arguments with defaults: callers normally pass only the location.
  def initialize(location, client: DEFAULT_CLIENT, pause: 1)
    @location = location   # @ = instance variable (one copy per object)
    @client   = client
    @pause    = pause      # seconds to wait between retries (0 in tests)
  end

  # Download, parse and save. Returns the saved Forecast records.
  # (Endless method definition: the body is the single expression after "=".)
  def call = store(download)

  # Network access and parsing only - no database work, so it is safe to run
  # on a background thread.
  def download = parse(fetch_json)

  # Saves the parsed rows in one database transaction and publishes a
  # "refresh.forecast_fetcher" event (see config/initializers/forecast_events.rb).
  def store(rows)
    ActiveSupport::Notifications.instrument("refresh.forecast_fetcher", location: location.to_s, days: rows.size) do
      Forecast.transaction do
        rows.map do |attributes|
          forecast = location.forecasts.find_or_initialize_by(forecast_date: attributes[:forecast_date])
          forecast.update!(attributes.merge(fetched_at: Time.current))
          forecast   # the block's last expression is its value, so map collects the records
        end
      end
    end
  end

  # Refreshes many locations at once (class method, called on ForecastFetcher itself).
  #
  # Downloads run on separate threads because they spend most of their time
  # waiting for the network, and CRuby releases its Global VM Lock (GVL) while a
  # thread waits on I/O, so the waits overlap. The database writes then happen
  # one after another on the calling thread, because SQLite allows one writer.
  #
  # Returns a Hash of { location => Array of Forecasts, or the Error that stopped it }.
  def self.refresh_all(locations = Location.order(:name).to_a)
    fetchers = locations.map { |location| new(location) }

    threads = fetchers.map do |fetcher|
      Thread.new do
        Thread.current.report_on_exception = false   # errors are re-raised by Thread#value below
        fetcher.download
      end
    end

    fetchers.zip(threads).to_h do |fetcher, thread|
      [ fetcher.location, fetcher.store(thread.value) ]   # Thread#value waits, then returns or re-raises
    rescue Error => e
      [ fetcher.location, e ]                             # one failed location does not stop the others
    end
  end

  private
    # Builds the request URL, for example
    # https://api.open-meteo.com/v1/forecast?latitude=-31.9523&longitude=115.8613&daily=...
    def request_uri
      ENDPOINT.dup.tap do |uri|
        uri.query = URI.encode_www_form(
          latitude: location.latitude.to_f,    # BigDecimal -> Float, otherwise plain Ruby
          longitude: location.longitude.to_f,  # would print it as "-0.319523e2"
          daily: DAILY_FIELDS.join(","),
          hourly: "relative_humidity_2m",
          timezone: location.timezone,
          past_days: PAST_DAYS,
          forecast_days: FUTURE_DAYS
        )
      end
    end

    # Sends the GET request and parses the JSON body, retrying transient failures.
    def fetch_json
      attempts = 0
      begin
        attempts += 1
        response = @client.call(request_uri)
        raise UnavailableError, "Open-Meteo returned HTTP #{response.code}" if response.code.to_i >= 500

        JSON.parse(response.body, symbolize_names: true)
      rescue *TRANSIENT_ERRORS, UnavailableError => e
        if attempts < MAX_ATTEMPTS
          sleep(@pause * attempts)   # wait a little longer after each failure
          retry                      # run the begin block again from the top
        end
        raise UnavailableError, "Open-Meteo unreachable after #{attempts} attempts (#{e.message})"
      rescue JSON::ParserError
        raise ResponseError, "Open-Meteo sent a response that is not valid JSON"
      ensure
        # Runs exactly once, whichever way the block finishes (not once per retry).
        Rails.logger.debug { "[ForecastFetcher] #{location}: #{attempts} attempt(s)" }
      end
    end

    # Checks the JSON's shape with pattern matching (case/in) and converts it into
    # one Hash of Forecast attributes per day.
    def parse(json)
      case json
      in { daily: { time: Array => dates, temperature_2m_min: Array => mins,
                    temperature_2m_max: Array => maxes, precipitation_sum: Array => rain },
           hourly: { time: Array => hours, relative_humidity_2m: Array => humidity } }
        humidity_by_day = daily_mean(hours, humidity)
        dates.each_with_index.map do |date, i|
          { forecast_date: Date.iso8601(date), temp_min_c: mins[i], temp_max_c: maxes[i],
            rainfall_mm: rain[i], humidity_pct: humidity_by_day[date] }
        end
      in { error: true, reason: String => reason }
        raise ResponseError, "Open-Meteo rejected the request: #{reason}"
      else
        raise ResponseError, "Open-Meteo response did not contain the expected fields"
      end
    end

    # Open-Meteo offers humidity only as hourly readings, so the daily mean is
    # computed here with a chain of Enumerable methods, each taking a block.
    #   hours  = ["2026-09-27T00:00", "2026-09-27T01:00", ...]
    #   values = [71, 69, nil, ...]          (nil = no reading for that hour)
    #   result = { "2026-09-27" => 68, ... }
    def daily_mean(hours, values)
      hours.zip(values)                                  # [["2026-09-27T00:00", 71], ...]
           .reject { |_hour, value| value.nil? }         # drop hours with no reading
           .group_by { |hour, _value| hour[0, 10] }      # key each pair by its date
           .transform_values { |pairs| pairs.sum { |_hour, value| value }.fdiv(pairs.size).round }
    end
end
