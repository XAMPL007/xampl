def make(d):
    if d == 0: return []
    return [make(d - 1), make(d - 1)]
def count(t):
    if len(t) == 0: return 1
    return 1 + count(t[0]) + count(t[1])
s = 0
for i in range(8): s += count(make(16))
print(s)
