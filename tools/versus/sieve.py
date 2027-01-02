n = 5000000
f = []
for i in range(n + 1): f.append(1)
c = 0
for i in range(2, n + 1):
    if f[i] == 1:
        c += 1
        j = i * i
        while j <= n:
            f[j] = 0
            j += i
print(c)
