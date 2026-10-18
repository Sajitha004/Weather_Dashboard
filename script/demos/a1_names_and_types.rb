# Part A demo 1 - Naming conventions and data types.
# Run: ruby script/demos/a1_names_and_types.rb
require "bigdecimal"

puts "== Naming: the first character decides what kind of name it is =="
MAX_DAYS = 14                       # Capital first letter   -> constant
$source  = "Open-Meteo"             # $ prefix               -> global variable
class Station
  @@count = 0                       # @@ prefix              -> class variable
  def initialize(name)
    @name = name                    # @ prefix               -> instance variable
    @@count += 1
  end

  def report
    city = @name                    # lower case             -> local variable
    { "MAX_DAYS" => defined?(MAX_DAYS), "$source" => defined?($source),
      "@@count" => defined?(@@count), "@name" => defined?(@name),
      "city" => defined?(city), "report" => defined?(report) }
  end
end
Station.new("Perth").report.each { |name, kind| puts format("  %-9s %s", name, kind) }

text = "perth"
puts "  upcase  (returns a copy): #{text.upcase}, original still #{text}"
text.upcase!                        # "!" suffix = mutates the receiver
puts "  upcase! (mutates):        #{text}"
puts "  predicate method (?):     #{text.empty?}"

puts "\n== Data types: every value is an object =="
[ 42, 2**100, 18.5, 1/3r, 2 + 3i, BigDecimal("0.1"), "Perth", :perth,
  nil, true, 1..7, [ 12.3, "WA", nil ], { min: 9.8, max: 20.7 } ].each do |value|
  puts format("  %-34s %s", value.inspect, value.class)
end

puts "\n== Exact vs approximate numbers =="
puts "  0.1 + 0.2 == 0.3                   -> #{0.1 + 0.2 == 0.3}  (Float is binary)"
puts "  BigDecimal 0.1 + 0.2 == 0.3        -> #{BigDecimal("0.1") + BigDecimal("0.2") == BigDecimal("0.3")}"
puts "  2**100 (no overflow, auto-grows)   -> #{2**100}"

puts "\n== Symbols are unique; strings are separate objects =="
puts "  :perth.equal?(:perth)   -> #{:perth.equal?(:perth)}"
puts "  \"perth\".equal?(\"perth\") -> #{"perth".equal?("perth")}"

puts "\n== Dynamic but strong typing =="
reading = 21
puts "  reading = 21     -> #{reading.class}"
reading = "21 C"
puts "  reading = \"21 C\" -> #{reading.class}  (a variable has no fixed type)"
begin
  5 + "5"
rescue TypeError => e
  puts "  5 + \"5\"          -> #{e.class}: #{e.message}  (no silent conversion)"
end

Reading = Data.define(:date, :max_c)   # immutable record type (Ruby 3.2+)
day = Reading.new(date: "2026-09-29", max_c: 17.5)
puts "\n  Data.define record: #{day.inspect}, frozen? #{day.frozen?}"
