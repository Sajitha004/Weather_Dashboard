# Command-line tasks for the Weather Dashboard.
#   bin/rails forecasts:refresh    download and save the weather for every location
#   bin/rails forecasts:benchmark  compare sequential vs threaded downloads
namespace :forecasts do
  # Monotonic clock: measures elapsed time and is not affected by clock changes.
  now = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }

  desc "Download the latest Open-Meteo forecast for every location"
  task refresh: :environment do
    started = now.call
    results = ForecastFetcher.refresh_all

    results.each do |location, result|
      case result   # pattern matching on the type of each result
      in ForecastFetcher::Error => error then puts "  FAILED  #{location}: #{error.message}"
      in Array => forecasts then puts "  OK      #{location}: #{forecasts.size} days saved"
      end
    end
    puts format("Refreshed %d locations in %.2f s", results.size, now.call - started)
  end

  desc "Compare sequential and threaded downloads (evidence for the concurrency section)"
  task benchmark: :environment do
    fetchers = Location.order(:name).map { |location| ForecastFetcher.new(location) }

    started = now.call
    fetchers.each(&:download)                              # one after another
    sequential = now.call - started

    started = now.call
    fetchers.map { |f| Thread.new { f.download } }.each(&:join)   # all at once
    threaded = now.call - started

    puts format("%d locations  sequential: %.2f s  threaded: %.2f s  speed-up: %.1fx",
                fetchers.size, sequential, threaded, sequential / threaded)
  end
end
