#include <stdio.h>
int main(void) { enum { n = 150 }; static long long a[n * n], b[n * n]; for (int i = 0; i < n * n; i++) { a[i] = i % 7; b[i] = i % 5; }
  long long s = 0; for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) { long long t = 0; for (int k = 0; k < n; k++) t += a[i * n + k] * b[k * n + j]; s += t; }
  printf("%lld\n", s); return 0; }
