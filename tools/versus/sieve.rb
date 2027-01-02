n = 5000000; f = Array.new(n + 1, 1); c = 0; i = 2
while i <= n; if f[i] == 1; c += 1; j = i * i; while j <= n; f[j] = 0; j += i; end; end; i += 1; end
puts c
