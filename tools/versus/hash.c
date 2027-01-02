#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#define CAP 131072
static char keys[CAP][16]; static long long vals[CAP]; static char used[CAP];
static unsigned h(const char *s) { unsigned x = 2166136261u; while (*s) { x ^= (unsigned char)*s++; x *= 16777619u; } return x; }
static long long *slot(const char *k) { unsigned i = h(k) & (CAP - 1); while (used[i] && strcmp(keys[i], k)) i = (i + 1) & (CAP - 1);
  if (!used[i]) { used[i] = 1; strcpy(keys[i], k); vals[i] = 0; } return &vals[i]; }
int main(void) { char b[16]; for (int i = 0; i < 1000000; i++) { sprintf(b, "k%d", i % 50000); *slot(b) = i; }
  long long s = 0; for (int i = 0; i < 1000000; i++) { sprintf(b, "k%d", i % 50000); s += *slot(b); } printf("%lld\n", s); return 0; }
