m = {}
for i in range(1000000): m["k" + str(i % 50000)] = i
s = 0
for i in range(1000000): s += m["k" + str(i % 50000)]
print(s)
