const n = 5000000; const f = []
for (let i = 0; i <= n; i++) f.push(1)
let c = 0
for (let i = 2; i <= n; i++) if (f[i] === 1) { c++; for (let j = i * i; j <= n; j += i) f[j] = 0 }
console.log(c)
