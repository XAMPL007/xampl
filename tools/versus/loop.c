#include <stdio.h>
long long run(long long n) { long long s = 0; for (long long i = 0; i < n; i++) s = s + i * 2 % 7; return s; }
int main(void) { printf("%lld\n", run(30000000)); return 0; }
