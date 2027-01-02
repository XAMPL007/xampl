local k = 2
local function fib(n) if n < k then return n end return fib(n - 1) + fib(n - 2) end
print(fib(32))
