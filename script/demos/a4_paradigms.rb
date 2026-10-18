# Part A demo 4 - Object-oriented, functional and structured programming in Ruby.
# Run: ruby script/demos/a4_paradigms.rb

puts "== Object-oriented: single inheritance plus mixins =="
module Summarisable                      # a mixin: behaviour without a class hierarchy
  def summary = "#{label}: #{value}#{unit}"
end

class Measurement                        # superclass
  attr_reader :value
  def initialize(value) = @value = value
  def unit = ""
end

class Temperature < Measurement          # single inheritance
  include Summarisable                   # ...plus any number of mixins
  include Comparable
  def label = "Temperature"
  def unit = " C"
  def <=>(other) = value <=> other.value
end

class Rainfall < Measurement
  include Summarisable
  def label = "Rainfall"
  def unit = " mm"
end

puts "  Method lookup order: #{Temperature.ancestors.take(5).join(' -> ')}"
puts "  Even numbers are objects: 5.class = #{5.class}, 5.even? = #{5.even?}"

readings = [ Temperature.new(17.5), Rainfall.new(4.2) ]
readings.each { |r| puts "  duck typing / dynamic binding: #{r.summary}" }
puts "  Comparable from one <=> method: #{[ Temperature.new(21), Temperature.new(9) ].max.summary}"

class Integer                            # open classes: any class can be reopened
  def to_fahrenheit = self * 9 / 5 + 32
end
puts "  Reopened Integer: 30.to_fahrenheit = #{30.to_fahrenheit}"

puts "\n== Functional style =="
maxima = [ 18.8, 19.1, 19.6, 21.6, 18.4, 17.5, 31.0 ].freeze   # frozen = immutable
to_f   = ->(c) { (c * 9 / 5 + 32).round(1) }                  # lambda (anonymous function)
hot    = ->(f) { f > 70 }
puts "  map/select (higher-order):   #{maxima.map(&to_f).select(&hot)}"
puts "  reduce (fold):               #{maxima.reduce(0) { |sum, t| sum + t }.round(1)}"
pipeline = to_f >> ->(f) { "#{f} F" }                        # function composition
puts "  composition (to_f >> label): #{pipeline.call(25)}"
add = ->(a, b) { a + b }.curry
puts "  currying: add.(10).(5) =     #{add.(10).(5)}"
multiples = (1..Float::INFINITY).lazy.map { |n| n * 7 }.select(&:even?).first(3)
puts "  lazy infinite sequence:      #{multiples}"
begin
  maxima << 40
rescue FrozenError => e
  puts "  mutation of frozen data ->   #{e.class}"
end

puts "\n== Structured / procedural: no class required =="
def mean(values) = values.sum.fdiv(values.size)

def classify(temp)
  if temp < 15 then "cold"
  elsif temp < 25 then "mild"
  else "hot"
  end
end
puts "  mean(maxima) = #{mean(maxima).round(2)}, classify(31.0) = #{classify(31.0)}"
