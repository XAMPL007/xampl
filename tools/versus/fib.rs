static K: std::sync::atomic::AtomicI32 = std::sync::atomic::AtomicI32::new(2);
fn fib(n: i32) -> i32 { if n < K.load(std::sync::atomic::Ordering::Relaxed) { return n } fib(n - 1) + fib(n - 2) }
fn main() { println!("{}", fib(32)); }
