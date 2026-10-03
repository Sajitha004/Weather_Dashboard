# Part B bad aspect 1 - dynamic typing: a missing value is only discovered at run time.
# Open-Meteo sends null for a reading it does not have; JSON.parse turns null into nil.
#
# First check the file:  ruby -wc script/demos/b_bad1_nil_error.rb   -> "Syntax OK"
# Then run it:           ruby script/demos/b_bad1_nil_error.rb
require "json"

body = '{"daily":{"time":["2026-10-04","2026-10-05"],' \
       '"temperature_2m_min":[9.8,null],"temperature_2m_max":[20.7,19.0]}}'
daily = JSON.parse(body)["daily"]
mins  = daily["temperature_2m_min"]    # => [9.8, nil]
maxes = daily["temperature_2m_max"]    # => [20.7, 19.0]

# Nothing in this definition says what types min and max must be, so Ruby
# accepts it without complaint - the check above reports "Syntax OK".
def range(min, max) = (max - min).round(1)

puts "Day 1 range: #{range(mins[0], maxes[0])} C"
begin
  puts "Day 2 range: #{range(mins[1], maxes[1])} C"
rescue TypeError, NoMethodError => e
  puts "Day 2 crashed at run time -> #{e.class}: #{e.message}"
end

begin
  puts "Mean minimum: #{mins.sum / mins.size}"
rescue TypeError => e
  puts "Mean crashed at run time  -> #{e.class}: #{e.message}"
end

begin
  puts "Warmest night: #{mins.max}"
rescue ArgumentError => e
  puts "max crashed at run time   -> #{e.class}: #{e.message}"
end

puts "\nThe defensive code the application needs instead:"
puts "  guard clause: #{mins[1].nil? || maxes[1].nil? ? 'no data' : range(mins[1], maxes[1])}"
puts "  compact:      mean = #{(mins.compact.sum / mins.compact.size).round(1)}, max = #{mins.compact.max}"
puts "  safe nav &.:  #{mins[1]&.round.inspect}"
