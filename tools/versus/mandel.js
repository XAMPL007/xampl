const n = 400; let c = 0
for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
  const cr = 2.0 * x / n - 1.5, ci = 2.0 * y / n - 1.0
  let zr = 0, zi = 0, i = 0
  while (i < 100 && zr * zr + zi * zi < 4.0) { const t = zr * zr - zi * zi + cr; zi = 2.0 * zr * zi + ci; zr = t; i++ }
  if (i === 100) c++
}
console.log(c)
