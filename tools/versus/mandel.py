n = 400
c = 0
for y in range(n):
    for x in range(n):
        cr = 2.0 * x / n - 1.5
        ci = 2.0 * y / n - 1.0
        zr = 0.0; zi = 0.0; i = 0
        while i < 100 and zr * zr + zi * zi < 4.0:
            t = zr * zr - zi * zi + cr
            zi = 2.0 * zr * zi + ci
            zr = t
            i += 1
        if i == 100: c += 1
print(c)
