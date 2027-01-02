local n = 150 local a, b = {}, {} for i = 0, n * n - 1 do a[i] = i % 7 b[i] = i % 5 end local s = 0
for i = 0, n - 1 do for j = 0, n - 1 do local t = 0 for k = 0, n - 1 do t = t + a[i * n + k] * b[k * n + j] end s = s + t end end
print(s)
