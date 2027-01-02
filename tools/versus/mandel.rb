n = 400; c = 0; y = 0
while y < n; x = 0; while x < n
  cr = 2.0 * x / n - 1.5; ci = 2.0 * y / n - 1.0; zr = 0.0; zi = 0.0; i = 0
  while i < 100 && zr * zr + zi * zi < 4.0; t = zr * zr - zi * zi + cr; zi = 2.0 * zr * zi + ci; zr = t; i += 1; end
  c += 1 if i == 100; x += 1; end; y += 1; end
puts c
