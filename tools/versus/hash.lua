local m = {} for i = 0, 999999 do m["k" .. (i % 50000)] = i end
local s = 0 for i = 0, 999999 do s = s + m["k" .. (i % 50000)] end print(string.format("%d", s))
