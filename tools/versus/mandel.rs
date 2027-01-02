fn main() { let n = 400; let mut c = 0; for y in 0..n { for x in 0..n { let cr = 2.0 * x as f64 / n as f64 - 1.5; let ci = 2.0 * y as f64 / n as f64 - 1.0;
  let (mut zr, mut zi, mut i) = (0.0f64, 0.0f64, 0); while i < 100 && zr * zr + zi * zi < 4.0 { let t = zr * zr - zi * zi + cr; zi = 2.0 * zr * zi + ci; zr = t; i += 1; } if i == 100 { c += 1; } } } println!("{}", c); }
