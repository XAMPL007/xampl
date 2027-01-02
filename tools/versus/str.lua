local t = {} for i = 1, 1000000 do t[i] = "ab" end local s = table.concat(t) print(#s)
