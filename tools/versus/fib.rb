$k = 2
def fib(n) = n < $k ? n : fib(n - 1) + fib(n - 2)
puts fib(32)
