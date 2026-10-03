# Part B good aspect 1 - blocks and Enumerable.
# Shows, stage by stage, how ForecastFetcher#daily_mean turns Open-Meteo's
# hourly humidity readings into one mean per day.
# Run: ruby script/demos/b_good1_enumerable_chain.rb

# Five hourly readings over two days (Open-Meteo sends 24 per day; nil = no reading).
hours  = %w[ 2026-09-29T00:00 2026-09-29T01:00 2026-09-29T02:00 2026-09-30T00:00 2026-09-30T01:00 ]
values = [ 82, nil, 78, 64, 70 ]

paired   = hours.zip(values)
puts "1. zip              -> #{paired.inspect}"

present  = paired.reject { |_hour, value| value.nil? }
puts "2. reject nil       -> #{present.inspect}"

by_day   = present.group_by { |hour, _value| hour[0, 10] }
puts "3. group_by date    -> #{by_day.inspect}"

means    = by_day.transform_values { |pairs| pairs.sum { |_hour, value| value }.fdiv(pairs.size).round }
puts "4. transform_values -> #{means.inspect}"

# The same four steps as one chain - this is the code used in the application.
chained = hours.zip(values)
               .reject { |_hour, value| value.nil? }
               .group_by { |hour, _value| hour[0, 10] }
               .transform_values { |pairs| pairs.sum { |_hour, value| value }.fdiv(pairs.size).round }
puts "\nOne chained expression gives the same result: #{chained == means}"
