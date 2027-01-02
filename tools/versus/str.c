#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { size_t cap = 16, len = 0; char *s = malloc(cap);
  for (int i = 0; i < 1000000; i++) { if (len + 2 >= cap) { cap *= 2; s = realloc(s, cap); } s[len++] = 'a'; s[len++] = 'b'; }
  printf("%zu\n", len); return 0; }
