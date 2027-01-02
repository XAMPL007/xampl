let k = 2
function fib(n) { if (n < k) return n; return fib(n - 1) + fib(n - 2) }
console.log(fib(32))
