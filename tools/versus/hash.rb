m = {}; i = 0; while i < 1000000; m["k#{i % 50000}"] = i; i += 1; end
s = 0; i = 0; while i < 1000000; s += m["k#{i % 50000}"]; i += 1; end; puts s
