const m = new Map()
for (let i = 0; i < 1000000; i++) m.set("k" + (i % 50000), i)
let s = 0
for (let i = 0; i < 1000000; i++) s += m.get("k" + (i % 50000))
console.log(s)
