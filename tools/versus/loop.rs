fn run(n: i64) -> i64 { let mut s = 0; for i in 0..n { s = s + i * 2 % 7; } s }
fn main() { let n: i64 = std::env::args().count() as i64 * 0 + 30000000; println!("{}", run(n)); }
