# Part A demo 2 - Expressions, assignment statements and control structures.
# Run: ruby script/demos/a2_expressions_and_control.rb

puts "== Operators are method calls, so classes can overload them =="
puts "  5 + 3        -> #{5 + 3}"
puts "  5.+(3)       -> #{5.+(3)}   (the same call written explicitly)"
puts "  \"ab\" + \"cd\"  -> #{"ab" + "cd"}"
puts "  [1, 2] + [3] -> #{[ 1, 2 ] + [ 3 ]}"
puts "  5 + 2.5      -> #{5 + 2.5}  (mixed mode: Integer is coerced to Float)"
puts "  7 / 2        -> #{7 / 2}    (integer division) ; 7.fdiv(2) -> #{7.fdiv(2)}"

# A user-defined type gets <, <=, >, between? and clamp by defining <=> only.
class Reading
  include Comparable
  attr_reader :celsius
  def initialize(celsius) = @celsius = celsius
  def <=>(other) = celsius <=> other.celsius
end
puts "  Reading(30) > Reading(18) -> #{Reading.new(30) > Reading.new(18)}"

puts "\n== Truthiness: only nil and false are false =="
[ 0, "", [], nil, false ].each { |v| puts format("  %-6s -> %s", v.inspect, v ? "truthy" : "falsy") }

puts "\n== Assignment is an expression =="
a, b = 12.3, 24.1                    # parallel (multiple) assignment
a, b = b, a                          # swap without a temporary variable
puts "  swapped: a=#{a}, b=#{b}"
cache = nil
cache ||= "computed once"            # assign only if nil/false (memoisation)
cache ||= "ignored"
puts "  ||= keeps the first value: #{cache}"
total = 10
total += 5                           # compound assignment; Ruby has no ++ or --
puts "  total += 5 -> #{total}"
x = (y = 3) * 2                      # an assignment returns the assigned value
puts "  x = (y = 3) * 2 -> x=#{x}, y=#{y}"
flag = true and false                # 'and' binds more loosely than '='
puts "  flag = true and false -> flag=#{flag}  (precedence trap)"

puts "\n== Selection =="
def describe(temp)
  case temp                          # case/when compares with ===, so ranges work
  when ...0    then "freezing"
  when 0...15  then "cold"
  when 15...25 then "mild"
  else              "hot"
  end
end
[ -2, 9.8, 18.5, 31 ].each { |t| puts "  #{t} C is #{describe(t)}" }
rain = 3.4
puts "  Take an umbrella" if rain > 1    # statement modifier
puts "  Dry day" unless rain > 1         # unless = if not

response = { daily: { time: [ "2026-09-29" ], temperature_2m_max: [ 17.5 ] } }
case response                          # pattern matching (Ruby 3.0+)
in { daily: { time: [ date ], temperature_2m_max: [ max ] } }
  puts "  pattern matched: #{date} max #{max} C"
in { error: true, reason: String => reason }
  puts "  API error: #{reason}"
end

puts "\n== Iteration =="
3.times { |i| print "  times:#{i}" }
puts
[ 12.3, nil, 11.9 ].each_with_index do |t, i|
  next if t.nil?                       # skip to the next element
  puts "  each: day #{i} min #{t}"
end
n = 0
n += 1 while n < 5                      # while as a modifier
puts "  while -> #{n}"
for day in 1..2 do end                 # rarely used: the variable leaks out of the loop
puts "  after for-loop, day is still defined: #{day}"
found = [ 18.5, 21.6, 31.0 ].find { |t| t > 20 }   # iterator with an early exit
puts "  first day above 20 C: #{found}"
