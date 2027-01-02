def make(d) = d == 0 ? [] : [make(d - 1), make(d - 1)]
def count(t) = t.empty? ? 1 : 1 + count(t[0]) + count(t[1])
s = 0; 8.times { s += count(make(16)) }; puts s
