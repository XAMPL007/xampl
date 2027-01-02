fn main() { let n = 5000000usize; let mut f = vec![true; n + 1]; let mut c = 0;
  for i in 2..=n { if f[i] { c += 1; let mut j = i * i; while j <= n { f[j] = false; j += i; } } } println!("{}", c); }
