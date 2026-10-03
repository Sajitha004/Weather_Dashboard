# Part A demo 6 - Exception handling and event handling.
# Run: ruby script/demos/a6_exceptions_and_events.rb

puts "== Exceptions are objects in a class hierarchy =="
[ ZeroDivisionError, NoMethodError, FrozenError ].each do |error_class|
  puts "  #{error_class.ancestors.grep(Class).take_while { |k| k != Object }.join(' < ')}"
end

class ForecastError < StandardError                # user-defined exception with extra data
  attr_reader :city

  def initialize(city, message = "no forecast available")
    super(message)
    @city = city
  end
end

puts "\n== raise / rescue / else / ensure, and the order they run in =="
def fetch(city, fail:)
  puts "  begin: fetching #{city}"
  raise ForecastError.new(city) if fail
  puts "  (still in begin)"
rescue ForecastError => e                           # handler bound by exception class
  puts "  rescue: #{e.class} for #{e.city} - #{e.message}"
else
  puts "  else: runs only when nothing was raised"
ensure
  puts "  ensure: always runs (like Java's finally)"
end
fetch("Perth", fail: false)
fetch("Hobart", fail: true)

puts "\n== retry: run the begin block again =="
attempts = 0
begin
  attempts += 1
  raise IOError, "timeout" if attempts < 3
  puts "  succeeded on attempt #{attempts}"
rescue IOError => e
  puts "  attempt #{attempts} failed (#{e.message}), retrying"
  retry
end

puts "\n== Propagation up the call stack, with the original cause kept =="
def parse(text) = Integer(text)                     # raises ArgumentError for bad input
def load_reading(text)
  parse(text)
rescue ArgumentError
  raise ForecastError.new("Perth", "bad reading #{text.inspect}")  # wraps the low-level error
end
begin
  load_reading("n/a")                               # ArgumentError travels up from parse...
rescue ForecastError => e                           # ...and arrives here wrapped
  puts "  caught #{e.class}: #{e.message}"
  puts "  cause: #{e.cause.class}: #{e.cause.message}"
end

puts "\n== A bare rescue only catches StandardError =="
begin
  begin
    raise NotImplementedError, "not written yet"  # a ScriptError, not a StandardError
  rescue => e                                       # bare rescue = rescue StandardError
    puts "  bare rescue caught it? #{e.class}"
  end
rescue NotImplementedError => e
  puts "  bare rescue did NOT catch #{e.class}; an outer, explicit handler did"
end

puts "\n== Event handling: publish/subscribe built from blocks =="
class EventBus
  def initialize = @listeners = Hash.new { |hash, name| hash[name] = [] }
  def on(name, &handler) = @listeners[name] << handler   # register a callback
  def emit(name, **payload) = @listeners[name].each { |handler| handler.call(**payload) }
end
bus = EventBus.new
bus.on(:refreshed) { |city:, days:| puts "  logger:  #{city} refreshed (#{days} days)" }
bus.on(:refreshed) { |city:, **| puts "  alerter: checking #{city} for extreme heat" }
bus.emit(:refreshed, city: "Perth", days: 14)    # the publisher does not know who listens
