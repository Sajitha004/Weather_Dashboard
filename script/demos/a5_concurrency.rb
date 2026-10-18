# Part A demo 5 - Concurrency: threads, synchronisation, the GVL and Ractors.
# Run: ruby script/demos/a5_concurrency.rb
require "etc"

clock = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }
timed = ->(&work) { start = clock.call; work.call; clock.call - start }

puts "== 1. Race condition and a Mutex (competition synchronisation) =="
total = 0
threads = 4.times.map do
  Thread.new do
    1_000.times do
      current = total                  # fetch
      Thread.pass                      # let another thread run (as a timer switch could)
      total = current + 1              # operate + store
    end
  end
end
threads.each(&:join)
puts "  without a lock: #{total} (expected 4000 - updates were lost)"

total = 0
lock = Mutex.new
4.times.map do
  Thread.new { 1_000.times { lock.synchronize { current = total; Thread.pass; total = current + 1 } } }
end.each(&:join)
puts "  with Mutex#synchronize: #{total}"

puts "\n== 2. Bounded buffer with SizedQueue (cooperation synchronisation) =="
buffer = SizedQueue.new(2)             # producer blocks when 2 items are waiting
producer = Thread.new do
  %w[ Perth Darwin Hobart ].each { |city| buffer << city; puts "  produced #{city}" }
  buffer << :done
end
consumer = Thread.new do
  while (city = buffer.pop) != :done   # consumer blocks while the buffer is empty
    puts "  consumed #{city}"
  end
end
[ producer, consumer ].each(&:join)

puts "\n== 3. The Global VM Lock (GVL): CPU-bound vs I/O-bound work =="
JOBS = 4
SIZE = 3_000_000
def crunch(n) = (1..n).sum { |i| i * 7919 % 101 }   # pure CPU work, no waiting

puts "  CPU cores on this machine: #{Etc.nprocessors}; #{JOBS} jobs of #{SIZE} steps"
sequential = timed.call { JOBS.times { crunch(SIZE) } }
threaded   = timed.call { JOBS.times.map { Thread.new { crunch(SIZE) } }.each(&:join) }
puts format("  CPU sequential : %5.2f s", sequential)
puts format("  CPU 4 threads  : %5.2f s  (x%.1f) - only one thread runs Ruby code at a time",
            threaded, sequential / threaded)

ractor_time = timed.call do
  ractors = JOBS.times.map { Ractor.new { crunch(SIZE) } }   # prints "experimental" warning
  # Ruby 4.0 removed Ractor#take in favour of Ractor#value (Feature #21262)
  ractors.each { |r| r.respond_to?(:value) ? r.value : r.take }
end
puts format("  CPU 4 Ractors  : %5.2f s  (x%.1f) - parallel on several cores", ractor_time, sequential / ractor_time)

io_sequential = timed.call { JOBS.times { sleep 0.5 } }       # sleep stands in for waiting on a network
io_threaded   = timed.call { JOBS.times.map { Thread.new { sleep 0.5 } }.each(&:join) }
puts format("  I/O sequential : %5.2f s", io_sequential)
puts format("  I/O 4 threads  : %5.2f s  (x%.1f) - the GVL is released while a thread waits",
            io_threaded, io_sequential / io_threaded)
