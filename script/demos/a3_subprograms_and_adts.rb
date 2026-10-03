# Part A demo 3 - Subprograms, abstract data types and encapsulation.
# Run: ruby script/demos/a3_subprograms_and_adts.rb

puts "== One method, many kinds of parameter =="
# positional, optional (default), splat, required keyword, optional keyword, double splat, block
def summarise(city, days = 7, *extra, unit:, precision: 1, **options, &format)
  label = "#{city}: #{days} days in #{unit}, precision #{precision}, extra=#{extra}, options=#{options}"
  format ? format.call(label) : label  # the last expression is the return value
end
puts "  " + summarise("Perth", unit: "C")
puts "  " + summarise("Hobart", 14, :rain, unit: "mm", precision: 0, chart: true) { |s| s.upcase }

puts "\n== Parameter passing: object references are passed by value =="
def shout!(text) = text.upcase!        # mutates the caller's object
def replace(text) = text = "Sydney"    # rebinds only the local name
city = +"perth"                        # + gives an unfrozen, mutable string
replace(city)
puts "  after replace: #{city}   (caller unchanged)"
shout!(city)
puts "  after shout!:  #{city}   (same object, mutated)"

puts "\n== Multiple return values =="
def min_max(values) = [ values.min, values.max ]
low, high = min_max([ 12.3, 9.8, 11.9 ])
puts "  low=#{low}, high=#{high}"

puts "\n== Blocks, procs and lambdas (subprograms as values) =="
def each_day(n) = n.times { |i| yield "day #{i + 1}" }   # yield calls the caller's block
each_day(2) { |d| puts "  block received #{d}" }
square = ->(x) { x * x }               # lambda: strict arity, return exits the lambda
loose  = proc { |x, y| "#{x.inspect}/#{y.inspect}" }  # proc: lenient arity
puts "  lambda.(4) -> #{square.(4)};  proc.call(1) -> #{loose.call(1)}"
begin
  square.call(1, 2)
rescue ArgumentError => e
  puts "  lambda.call(1, 2) -> ArgumentError: #{e.message}"
end
def make_counter
  count = 0
  -> { count += 1 }                    # a closure keeps `count` alive after return
end
counter = make_counter
counter.call
counter.call
puts "  closure counter on 3rd call -> #{counter.call}"

puts "\n== An abstract data type with hidden state =="
module Weather                         # module used as a namespace
  class RainGauge
    attr_reader :unit                  # generates a public reader only

    def initialize(unit = "mm")
      @readings = []                   # instance variables are never visible outside
      @unit = unit
    end

    def record(mm)
      validate!(mm)
      @readings << mm
      self                             # returning self allows chained calls
    end

    def total = @readings.sum

    private                            # methods below can only be called from inside

    def validate!(mm)
      raise ArgumentError, "rain cannot be negative" if mm.negative?
    end
  end
end
gauge = Weather::RainGauge.new.record(2.1).record(3.8)
puts "  total: #{gauge.total} #{gauge.unit}"
begin
  gauge.validate!(1)
rescue NoMethodError => e
  puts "  gauge.validate!(1) -> NoMethodError: #{e.message[/private method .validate!./]}"
end
gauge.instance_variable_get(:@readings) << -50     # reflection ignores encapsulation
puts "  but reflection can still reach the state: total is now #{gauge.total}"
