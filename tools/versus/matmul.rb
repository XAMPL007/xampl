n = 150; a = Array.new(n * n) { |i| i % 7 }; b = Array.new(n * n) { |i| i % 5 }; s = 0; i = 0
while i < n; j = 0; while j < n; t = 0; k = 0; while k < n; t += a[i * n + k] * b[k * n + j]; k += 1; end; s += t; j += 1; end; i += 1; end
puts s
