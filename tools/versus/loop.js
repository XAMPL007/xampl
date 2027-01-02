function run(n) { let s = 0; for (let i = 0; i < n; i++) s = s + i * 2 % 7; return s }
console.log(run(30000000))
