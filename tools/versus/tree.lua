local function make(d) if d == 0 then return {} end return {make(d - 1), make(d - 1)} end
local function count(t) if #t == 0 then return 1 end return 1 + count(t[1]) + count(t[2]) end
local s = 0 for i = 1, 8 do s = s + count(make(16)) end print(s)
