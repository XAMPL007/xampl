fn main() { let n = 150usize; let mut a = vec![0i64; n * n]; let mut b = vec![0i64; n * n]; for i in 0..n * n { a[i] = (i % 7) as i64; b[i] = (i % 5) as i64; }
  let mut s = 0i64; for i in 0..n { for j in 0..n { let mut t = 0; for k in 0..n { t += a[i * n + k] * b[k * n + j]; } s += t; } } println!("{}", s); }
