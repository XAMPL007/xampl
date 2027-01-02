local n = 5000000 local f = {} for i = 0, n do f[i] = 1 end local c = 0
for i = 2, n do if f[i] == 1 then c = c + 1 local j = i * i while j <= n do f[j] = 0 j = j + i end end end
print(c)
