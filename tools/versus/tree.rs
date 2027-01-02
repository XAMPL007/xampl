enum T { Leaf, Node(Box<T>, Box<T>) }
fn make(d: u32) -> T { if d == 0 { T::Leaf } else { T::Node(Box::new(make(d - 1)), Box::new(make(d - 1))) } }
fn count(t: &T) -> u64 { match t { T::Leaf => 1, T::Node(l, r) => 1 + count(l) + count(r) } }
fn main() { let mut s = 0; for _ in 0..8 { s += count(&make(16)); } println!("{}", s); }
