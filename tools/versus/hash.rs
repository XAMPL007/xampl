use std::collections::HashMap;
fn main() { let mut m: HashMap<String, i64> = HashMap::new(); for i in 0..1000000i64 { m.insert(format!("k{}", i % 50000), i); }
  let mut s = 0i64; for i in 0..1000000i64 { s += m[&format!("k{}", i % 50000)]; } println!("{}", s); }
