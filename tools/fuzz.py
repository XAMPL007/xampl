#!/usr/bin/env python3
# tools/fuzz.py: two kinds of random testing for Xampl (plan B3).
#   diff N   make N random programs from the native-ready part of the language, run each with
#            `xampl run` and as a native `xampl build` program, and report any difference
#   read N   take the repo's .xa/.xampl/.halo files, damage them at random (cut, repeat, swap and
#            change bytes), and make sure `xampl check` never crashes or hangs: it must answer
#            with exit code 0 or 1 every time
# Every failing input is saved in fuzz-out/ (made next to this repo) so it can become a
# conformance file. Usage: python tools/fuzz.py diff 200 [seed]   python tools/fuzz.py read 500 [seed]
import os, random, subprocess, sys, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
XAMPL = os.path.join(ROOT, "bin", "xampl.exe" if os.name == "nt" else "xampl")
OUT = os.path.join(ROOT, "fuzz-out")


class Gen:
    """Random programs that both the interpreter and the native compiler accept: whole numbers,
    + - * and % with a positive constant, comparisons, on/or/el, rep loops with fixed bounds,
    memories that only call memories above them."""

    def __init__(self, rnd):
        self.r = rnd
        self.mems = []  # (name, number of values)
        self.texts = []  # names that hold text (top level and the current block)

    def num(self):
        return str(self.r.randint(-20, 20))

    def expr(self, names, depth=0):
        r = self.r
        if depth > 3 or r.random() < 0.3:
            if names and r.random() < 0.6:
                return r.choice(names)
            return self.num()
        k = r.random()
        if k < 0.45:
            op = r.choice(["+", "-", "*"])
            return f"({self.expr(names, depth + 1)} {op} {self.expr(names, depth + 1)})"
        if k < 0.6:
            return f"({self.expr(names, depth + 1)} % {r.randint(1, 9)})"
        if k < 0.7:
            return f"(-{self.expr(names, depth + 1)})"
        if k < 0.85 and self.mems:
            name, n = r.choice(self.mems)
            args = ", ".join(self.expr(names, depth + 1) for _ in range(n))
            return f"{name}({args})"
        return f"({self.expr(names, depth + 1)} % {r.randint(1, 9)})"

    def text(self, names, texts, depth=0):
        """a text expression: literals, joins with numbers, names holding text, str()"""
        r = self.r
        k = r.random()
        if texts and k < 0.35:
            return r.choice(texts)
        if k < 0.55 or depth > 2:
            return '"' + r.choice(["a", "bc", "", "xyz", "q1"]) + '"'
        if k < 0.75:
            return f"({self.text(names, texts, depth + 1)} + {self.expr(names, 2)})"
        if k < 0.9:
            return f"({self.text(names, texts, depth + 1)} + {self.text(names, texts, depth + 1)})"
        return f"str({self.expr(names, 2)})"

    def cond(self, names):
        op = self.r.choice(["<", "<=", ">", ">=", "==", "!="])
        c = f"{self.expr(names, 2)} {op} {self.expr(names, 2)}"
        if self.r.random() < 0.2:
            c = f"{c} && {self.expr(names, 3)} < {self.expr(names, 3)}"
        return c

    def block(self, names, depth, ind, in_mem):
        r = self.r
        lines = []
        local = list(names)
        for _ in range(r.randint(1, 4)):
            k = r.random()
            pad = "    " * ind
            if k < 0.3 or not local:
                v = f"v{r.randint(0, 999)}"
                while v in local:
                    v = f"v{r.randint(0, 999)}"
                lines.append(f"{pad}{v} := {self.expr(local)}")
                local.append(v)
            elif k < 0.5:
                v = r.choice(local)
                lines.append(f"{pad}{v} <- {self.expr(local)} % 1000")
            elif k < 0.65 and depth < 2:
                lines.append(f"{pad}on {self.cond(local)} {{")
                lines += self.block(local, depth + 1, ind + 1, in_mem)
                if r.random() < 0.5:
                    lines.append(f"{pad}}} el {{")
                    lines += self.block(local, depth + 1, ind + 1, in_mem)
                lines.append(f"{pad}}}")
            elif k < 0.75 and depth < 2:
                i = f"i{r.randint(0, 99)}"
                lines.append(f"{pad}rep {i} in 0..{r.randint(0, 5)} {{")
                lines += self.block(local + [i], depth + 1, ind + 1, in_mem)
                lines.append(f"{pad}}}")
            elif in_mem and k < 0.8:
                lines.append(f"{pad}^ {self.expr(local)}")
                break
            elif k < 0.88:
                t = f"t{r.randint(0, 999)}"
                while t in local or t in self.texts:
                    t = f"t{r.randint(0, 999)}"
                lines.append(f"{pad}{t} := {self.text(local, self.texts)}")
                if r.random() < 0.5:
                    lines.append(f"{pad}{t} <- {t} + {self.text(local, self.texts)}")
                lines.append(f"{pad}say({t}, len({t}), {t} == {self.text(local, self.texts)})")
            else:
                lines.append(f"{pad}say({self.expr(local)})")
        return lines

    def program(self):
        r = self.r
        out = []
        for m in range(r.randint(0, 3)):
            n = r.randint(1, 2)
            ps = [f"p{j}" for j in range(n)]
            out.append(f"mem f{m}({', '.join(p + ': num' for p in ps)}) -> num {{")
            out += self.block(ps, 1, 1, True)
            out.append(f"    ^ {self.expr(ps)}")
            out.append("}")
            self.mems.append((f"f{m}", n))
        names = []
        for _ in range(r.randint(1, 3)):
            v = f"g{len(names)}"
            out.append(f"{v} := {self.expr(names)}")
            names.append(v)
        out += self.block(names, 0, 0, False)
        out.append(f"say({', '.join(names)})")
        return "\n".join(out) + "\n"


def run(args, timeout=20):
    try:
        p = subprocess.run(args, capture_output=True, timeout=timeout)
        return p.returncode, p.stdout.decode("utf-8", "replace"), p.stderr.decode("utf-8", "replace")
    except subprocess.TimeoutExpired:
        return "timeout", "", ""


def save(kind, i, text, why):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, f"{kind}_{i}.xa")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"# {why}\n" + text)
    return path


def diff(n, seed):
    rnd = random.Random(seed)
    work = os.path.join(OUT, "work")
    os.makedirs(work, exist_ok=True)
    src, exe = os.path.join(work, "p.xa"), os.path.join(work, "p.exe")
    bad = 0
    for i in range(n):
        text = Gen(rnd).program()
        with open(src, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
        c1, o1, e1 = run([XAMPL, "run", src])
        if c1 != 0:
            if "X04" not in e1:  # a runtime stop like recursion is fine; anything else is not
                bad += 1
                print("run failed:", save("diff", i, text, e1.strip()))
            continue
        c2, _, e2 = run([XAMPL, "build", src, "-o", exe])
        if c2 != 0:
            bad += 1
            print("build failed:", save("diff", i, text, e2.strip()))
            continue
        c3, o3, _ = run([exe])
        if o1 != o3 or c3 != 0:
            bad += 1
            print("differs:", save("diff", i, text, f"run {o1!r} native {o3!r}"))
    print(f"diff: {n} programs, {bad} problem(s)")
    return bad


def damage(rnd, b):
    b = bytearray(b)
    for _ in range(rnd.randint(1, 6)):
        if not b:
            break
        k = rnd.random()
        i = rnd.randrange(len(b))
        if k < 0.3:
            b[i] = rnd.choice(b"{}()[]:=<-^#\"\n ;.,0a!&|")
        elif k < 0.5:
            del b[i:i + rnd.randint(1, 20)]
        elif k < 0.7:
            j = rnd.randrange(len(b))
            b[i:i] = b[j:j + rnd.randint(1, 40)]
        elif k < 0.85:
            b[i] = rnd.randrange(256)
        else:
            b = b[:i]
    return bytes(b)


def read(n, seed):
    rnd = random.Random(seed)
    files = [f for e in ("xa", "xampl", "halo") for f in glob.glob(os.path.join(ROOT, "**", f"*.{e}"), recursive=True)
             if "fuzz-out" not in f]
    work = os.path.join(OUT, "work")
    os.makedirs(work, exist_ok=True)
    src = os.path.join(work, "r.xa")
    bad = 0
    for i in range(n):
        with open(rnd.choice(files), "rb") as f:
            b = damage(rnd, f.read())
        with open(src, "wb") as f:
            f.write(b)
        c, _, e = run([XAMPL, "check", src, "--no-cache"], timeout=10)
        if c not in (0, 1):
            bad += 1
            print("crash:", save("read", i, b.decode("utf-8", "replace"), f"exit {c}: {e.strip()[:200]}"))
    print(f"read: {n} damaged files, {bad} crash(es)")
    return bad


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "diff"
    n = int(sys.argv[2]) if len(sys.argv) > 2 else 100
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    sys.exit(1 if (diff if what == "diff" else read)(n, seed) else 0)
