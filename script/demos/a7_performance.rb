# Part A demo 7 - Readability, writability and performance trade-offs.
# Run: ruby script/demos/a7_performance.rb
#      ruby --yjit script/demos/a7_performance.rb   (on Linux/macOS, to compare with the JIT)

puts "Ruby #{RUBY_VERSION} on #{RUBY_PLATFORM}"
jit = if defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled? then "YJIT enabled"
elsif defined?(RubyVM::YJIT) then "YJIT available but not enabled (run with --yjit)"
else "YJIT not included in this build (it supports only Linux, macOS and BSD)"
end
puts "JIT: #{jit}"

readings = Array.new(2_000_000) { |i| 40 + (i * 7919 % 60) }   # 2 million humidity readings

clock = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
def measure(label, clock)
  start = clock.call
  result = yield
  puts format("  %-40s %8.1f ms   mean = %.3f", label, (clock.call - start) * 1000, result)
end

puts "\nFour ways to write the same mean (most writable first):"
measure("readings.sum.fdiv(readings.size)", clock) { readings.sum.fdiv(readings.size) }
measure("readings.sum { |r| r }.fdiv(size)", clock) { readings.sum { |r| r }.fdiv(readings.size) }
measure("readings.each { |r| total += r }", clock) do
  total = 0
  readings.each { |r| total += r }
  total.fdiv(readings.size)
end
measure("while i < size ... end (C-style loop)", clock) do
  total = 0
  i = 0
  while i < readings.size
    total += readings[i]
    i += 1
  end
  total.fdiv(readings.size)
end
