#include <stdio.h>
#include <stdlib.h>
int main(void) { int n = 5000000; char *f = malloc(n + 1); for (int i = 0; i <= n; i++) f[i] = 1; int c = 0;
  for (long long i = 2; i <= n; i++) if (f[i]) { c++; for (long long j = i * i; j <= n; j += i) f[j] = 0; }
  printf("%d\n", c); return 0; }
