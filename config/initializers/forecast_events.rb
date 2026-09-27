# Event handling (publish/subscribe).
#
# ForecastFetcher#store *publishes* a "refresh.forecast_fetcher" event each time
# it saves a location's forecasts. This block *subscribes* to that event. The
# publisher does not know who is listening, so new reactions (logging, metrics,
# e-mail alerts) can be added here without changing the service itself.
ActiveSupport::Notifications.subscribe("refresh.forecast_fetcher") do |event|
  Rails.logger.info(
    format("[event] %<location>s: %<days>d days saved in %<ms>.1f ms",
           location: event.payload[:location], days: event.payload[:days], ms: event.duration)
  )
end
