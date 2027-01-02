#include <stdio.h>
int k = 2;
int fib(int n) { if (n < k) return n; return fib(n - 1) + fib(n - 2); }
int main(void) { printf("%d\n", fib(32)); return 0; }
