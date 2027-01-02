n = 150
a = []; b = []
for i in range(n * n):
    a.append(i % 7); b.append(i % 5)
s = 0
for i in range(n):
    for j in range(n):
        t = 0
        for k in range(n): t = t + a[i * n + k] * b[k * n + j]
        s += t
print(s)
