function make(d) { if (d === 0) return []; return [make(d - 1), make(d - 1)] }
function count(t) { if (t.length === 0) return 1; return 1 + count(t[0]) + count(t[1]) }
let s = 0
for (let i = 0; i < 8; i++) s += count(make(16))
console.log(s)
