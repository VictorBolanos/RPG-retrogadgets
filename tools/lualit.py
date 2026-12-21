"""Parser minimo de literales Lua (tablas, strings, numeros, bools) para el chequeo."""
import re

class Raw:
    def __init__(self, s): self.s = s
    def __repr__(self): return "Raw(%s)" % self.s

TOKEN = re.compile(r"""
 (?P<ws>\s+)
|(?P<lcom>--\[(?P<eq>=*)\[.*?\](?P=eq)\])
|(?P<com>--[^\n]*)
|(?P<lstr>\[(?P<eq2>=*)\[.*?\](?P=eq2)\])
|(?P<str>"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')
|(?P<num>0x[0-9a-fA-F]+|\d+\.?\d*(?:[eE][-+]?\d+)?|\.\d+)
|(?P<name>[A-Za-z_][A-Za-z_0-9]*)
|(?P<op>\.\.\.|\.\.|==|~=|<=|>=|[{}\[\]()=,;.:#+\-*/%^<>])
""", re.S | re.X)

def unescape(s):
    body = s[1:-1]
    out = []; i = 0
    while i < len(body):
        c = body[i]
        if c == "\\":
            n = body[i+1]
            if n.isdigit():
                m = re.match(r"\d{1,3}", body[i+1:]).group(0)
                out.append(chr(int(m))); i += 1 + len(m); continue
            out.append({"n": "\n", "t": "\t", "\\": "\\", '"': '"', "'": "'"}.get(n, n)); i += 2; continue
        out.append(c); i += 1
    return "".join(out)

def tokenize(src):
    toks = []
    pos = 0
    while pos < len(src):
        m = TOKEN.match(src, pos)
        if not m:
            raise SyntaxError("token en %d: %r" % (pos, src[pos:pos+30]))
        pos = m.end()
        k = m.lastgroup
        if k in ("ws", "lcom", "com"):
            continue
        if k == "eq" or k == "eq2":
            k = "lstr" if m.group("lstr") else "lcom"
        line = src.count("\n", 0, m.start()) + 1
        if k == "str":
            toks.append(("str", unescape(m.group(0)), line))
        elif k == "lstr":
            toks.append(("str", re.sub(r"^\[=*\[\n?|\]=*\]$", "", m.group(0)), line))
        elif k == "num":
            v = m.group(0)
            toks.append(("num", int(v, 16) if v.startswith("0x") else (float(v) if "." in v or "e" in v.lower() else int(v)), line))
        else:
            toks.append((k, m.group(0), line))
    return toks

class P:
    def __init__(self, toks, i=0): self.t = toks; self.i = i
    def peek(self, o=0):
        j = self.i + o
        return self.t[j] if j < len(self.t) else ("eof", None, 0)
    def next(self):
        t = self.peek(); self.i += 1; return t
    def value(self):
        k, v, line = self.peek()
        if v == "{":
            return self.table()
        if k == "str" and self.peek(1)[1] in (",", "}", ";", None) or (k == "str" and self.peek(1)[0] == "eof"):
            self.next(); return v
        if k == "num" and self.peek(1)[1] in (",", "}", ";"):
            self.next(); return v
        if v == "-" and self.peek(1)[0] == "num" and self.peek(2)[1] in (",", "}", ";"):
            self.next(); return -self.next()[1]
        if v in ("true", "false", "nil") and self.peek(1)[1] in (",", "}", ";"):
            self.next(); return {"true": True, "false": False, "nil": None}[v]
        # expresion cualquiera: hasta , o } a profundidad 0
        depth = 0; parts = []
        while True:
            k, v, line = self.peek()
            if k == "eof": break
            if depth == 0 and v in (",", "}", ";"): break
            if v in ("{", "(", "["): depth += 1
            if v in ("}", ")", "]"): depth -= 1
            if v == "function": depth += 1
            if v == "end": depth -= 1
            parts.append(v if k != "str" else repr(v)); self.next()
        return Raw(" ".join(str(p) for p in parts))
    def table(self):
        assert self.next()[1] == "{"
        arr = []; d = {}; lines = {}
        n = 1
        while self.peek()[1] != "}":
            k, v, line = self.peek()
            if k == "name" and self.peek(1)[1] == "=":
                self.next(); self.next(); key = v
                if key in d: DUPS.append((key, line))
                d[key] = self.value(); lines[key] = line
            elif v == "[":
                self.next(); kv = self.next()[1]; assert self.next()[1] == "]"; assert self.next()[1] == "="
                if kv in d: DUPS.append((kv, line))
                d[kv] = self.value(); lines[kv] = line
            else:
                d[n] = self.value(); lines[n] = line; n += 1
            if self.peek()[1] in (",", ";"): self.next()
        self.next()
        d["__line"] = lines
        return d

DUPS = []
_CACHE = {}

def find_assign(src, name):
    """Devuelve la tabla asignada a `name = {` (p.ej. 'C1Chapters.CHAPTER_0')."""
    toks = _CACHE.get(id(src)) or _CACHE.setdefault(id(src), tokenize(src))
    parts = name.split(".")
    for i in range(len(toks) - 2*len(parts) - 2):
        ok = True
        j = i
        for pi, p in enumerate(parts):
            if toks[j][1] != p: ok = False; break
            j += 1
            if pi < len(parts) - 1:
                if toks[j][1] != ".": ok = False; break
                j += 1
        if ok and toks[j][1] == "=" and toks[j+1][1] == "{" and (i == 0 or toks[i-1][1] not in (".", ":")):
            return P(toks, j + 1).table()
    return None

def parse_return(src):
    toks = tokenize(src)
    for i, t in enumerate(toks):
        if t[1] == "return" and toks[i+1][1] == "{":
            return P(toks, i + 1).table()
