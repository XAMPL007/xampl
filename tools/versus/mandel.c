#include <stdio.h>
int main(void) { int n = 400, c = 0;
  for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) { double cr = 2.0 * x / n - 1.5, ci = 2.0 * y / n - 1.0, zr = 0, zi = 0; int i = 0;
    while (i < 100 && zr * zr + zi * zi < 4.0) { double t = zr * zr - zi * zi + cr; zi = 2.0 * zr * zi + ci; zr = t; i++; } if (i == 100) c++; }
  printf("%d\n", c); return 0; }
