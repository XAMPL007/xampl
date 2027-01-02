def run(n) s = 0; i = 0; while i < n; s = s + i * 2 % 7; i += 1; end; s end
puts run(30000000)
