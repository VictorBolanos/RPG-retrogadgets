"""build_graph.py - Grafo compacto del proyecto para empezar conversaciones con poco contexto.

Genera (solo stdlib):
  docs/graph/GRAPH.md     indice corto: archivos, requires, orden de update(), datos del cartucho
                          (tablas, enemigos, NPCs, mapas) y resumen de capitulos.
  docs/graph/FUNCTIONS.md funciones de cada archivo con linea, a quien llaman y quien las llama.
  docs/graph/CHAPTERS.md  grafo de eventos de cada capitulo (id, tipo, saltos, condiciones, flags, lugar).
  docs/graph/graph.json   lo mismo en JSON (nodos y aristas) para herramientas.

Uso: python -I tools/build_graph.py   (desde la raiz del repo). Rehazlo tras cambiar codigo o capitulos.
"""
import os, re, sys, json, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lualit  # noqa: E402

OUT = os.path.join(ROOT, "docs", "graph")
SKIP = ("Backups", "tools", ".")

def rel(p): return os.path.relpath(p, ROOT).replace("\\", "/")
def rd(p): return open(p, encoding="utf-8").read()

files = [os.path.join(ROOT, "GameController.lua")] + sorted(
    p for p in glob.glob(os.path.join(ROOT, "Scripts", "**", "*.lua"), recursive=True)
    if not any(part.startswith(SKIP) for part in rel(p).split("/")))

# Nombres de modulo: lo que devuelve cada require (local X = require("..."))
MODULES = {}
for p in files:
    base = os.path.splitext(os.path.basename(p))[0]
    MODULES[base] = rel(p)
ALIASES = {"player": "Player", "self": None}

FUNC_RE = re.compile(r"^(local\s+)?function\s+([\w.:]+)\s*\(([^)]*)\)", re.M)
CALL_RE = re.compile(r"\b([A-Za-z_]\w*)\s*([:.])\s*([A-Za-z_]\w*)\s*\(")
GCALL_RE = re.compile(r"(?<![\w.:])([A-Za-z_]\w*)\s*\(")
LUA_KW = set("if then else elseif end for while do repeat until return local function and or not in nil true false".split())
BUILTINS = set("print pairs ipairs tostring tonumber type math string table require setmetatable getmetatable pcall error select next rawget rawset unpack assert vec2 Color ColorRGBA ColorHSV sleep".split())

info = {}          # file -> {requires, funcs:[(name,line,args)], calls:{func:set}}
defined = {}       # nombre completo -> file
for p in files:
    src = rd(p)
    nocom = re.sub(r"--[^\n]*", "", src)
    reqs = []
    for r in re.findall(r'(?:local\s+(\w+)\s*=\s*)?require\("([^"]+)"\)', nocom):
        if r[1] not in [x[1] for x in reqs]:
            reqs.append(r)
    funcs = []
    starts = []
    for m in FUNC_RE.finditer(src):
        name = m.group(2)
        line = src.count("\n", 0, m.start()) + 1
        funcs.append((name, line, m.group(3).strip(), bool(m.group(1))))
        starts.append((m.start(), name))
        defined.setdefault(name, rel(p))
    info[rel(p)] = {"src": src, "requires": reqs, "funcs": funcs, "starts": starts, "lines": src.count("\n") + 1}

# Globales de GameController (funciones sin modulo) para el grafo de llamadas
gc_funcs = {f[0] for f in info["GameController.lua"]["funcs"] if "." not in f[0] and ":" not in f[0]}

def module_of(name, file):
    if ":" in name or "." in name:
        return re.split(r"[:.]", name)[0]
    return None

calls = {}  # (file, func) -> set de destinos
for f, d in info.items():
    src = d["src"]
    starts = d["starts"] + [(len(src), None)]
    base = os.path.splitext(os.path.basename(f))[0]
    for i in range(len(starts) - 1):
        body = src[starts[i][0]:starts[i + 1][0]]
        body = re.sub(r"--[^\n]*", "", body)
        body = body.split("\n", 1)[1] if "\n" in body else ""
        body = re.sub(r'"(?:\\.|[^"\\])*"', '""', body)
        fname = starts[i][1]
        own = module_of(fname, f) or base
        out = set()
        for m in CALL_RE.finditer(body):
            recv, sep, meth = m.groups()
            if recv == "self":
                recv = own if own in MODULES else base
            recv = ALIASES.get(recv, recv) or recv
            if recv in MODULES and recv != "BD":
                out.add("%s%s%s" % (recv, sep, meth))
        for m in GCALL_RE.finditer(body):
            g = m.group(1)
            if g in gc_funcs and g not in LUA_KW and g not in BUILTINS and g != fname:
                out.add(g)
        calls[(f, fname)] = out

# Quien llama a cada funcion (inverso)
callers = {}
for (f, fn), outs in calls.items():
    for o in outs:
        callers.setdefault(o.replace(".", ":"), set()).add(fn)

# ---------- update() de GameController: orden de llamadas ----------
gsrc = info["GameController.lua"]["src"]
m = re.search(r"^function update\(\)(.*?)^end", gsrc, re.M | re.S)
update_order = []
if m:
    body = re.sub(r"--[^\n]*", "", m.group(1))
    for c in re.finditer(r"(?<![\w.:])([A-Z]\w*(?:[:.]\w+)?)\s*\(", body):
        n = c.group(1)
        if n not in update_order and n not in ("vec2", "Color"):
            update_order.append(n)

# ---------- datos del cartucho ----------
cart_dir = os.path.join(ROOT, "Scripts", "Carts")
carts = sorted(d for d in os.listdir(cart_dir) if os.path.isdir(os.path.join(cart_dir, d)))

def arr(t):
    out = []; i = 1
    while isinstance(t, dict) and i in t:
        out.append(t[i]); i += 1
    return out

def short(v):
    return v if isinstance(v, (int, float, str)) else None

lines = []
W = lines.append
W("# GRAPH - mapa compacto del proyecto (generado por tools/build_graph.py; no editar a mano)")
W("")
W("Lee esto al empezar en vez de abrir archivos enteros. Funciones con linea y llamadas: `FUNCTIONS.md`")
W("(busca con grep). Eventos, saltos y flags de cada capitulo: `CHAPTERS.md`. JSON: `graph.json`.")
W("Historia y spoilers: solo en `docs/WORLD.md`.")
W("")
W("## Archivos")
W("")
W("| Archivo | Lineas | Funciones | require |")
W("|---|---|---|---|")
for f, d in info.items():
    reqs = ", ".join(os.path.basename(r[1]) for r in d["requires"])
    W("| `%s` | %d | %d | %s |" % (f, d["lines"], len(d["funcs"]), reqs))
W("")
W("## update() (GameController): orden de llamadas")
W("")
W(" > ".join(update_order))
W("")
fn_lines = []
FW = fn_lines.append
FW("# FUNCTIONS - funciones de cada archivo (generado por tools/build_graph.py; no editar a mano)")
FW("")
FW("`nombre(args) :linea  -> a quien llama  <- quien la llama`. Busca aqui con grep antes de abrir el archivo.")
for f, d in info.items():
    if not d["funcs"]:
        continue
    FW("")
    FW("## %s" % f)
    for name, line, args, is_local in d["funcs"]:
        outs = sorted(calls.get((f, name), ()))
        ins = sorted(callers.get(name.replace(".", ":"), set()) - {name})
        s = "- `%s%s(%s)` :%d" % ("local " if is_local else "", name, args, line)
        if outs:
            s += "  -> " + ", ".join(outs[:12]) + (" ..." if len(outs) > 12 else "")
        if ins and (":" in name or "." in name):
            s += "  <- " + ", ".join(ins[:6]) + (" ..." if len(ins) > 6 else "")
        FW(s)

chap_lines = []
C = chap_lines.append
C("# CHAPTERS - grafo de eventos (generado por tools/build_graph.py; no editar a mano)")
C("")
C("Formato: `id tipo [lugar] -> destinos {condiciones} +flag`. `dec` = decision (opciones `\"texto\"->id`),")
C("`?` = branch (onTrue/onFalse), `chk` = tirada (onPass/onFail), `cmb` = combate (enemigos; V/D/F = victoria/derrota/huida).")
C("Los textos del dialogo no se copian (estan en C1Chapters.lua, en la linea indicada).")

graph_json = {"files": {}, "calls": [], "chapters": {}}
for f, d in info.items():
    graph_json["files"][f] = {"lines": d["lines"], "requires": [r[1] for r in d["requires"]],
                              "functions": [{"name": n, "line": l, "args": a} for n, l, a, _ in d["funcs"]]}
for (f, fn), outs in calls.items():
    for o in sorted(outs):
        graph_json["calls"].append([f + ":" + fn, o])

TYPES = {"dialogue": "dlg", "decision": "dec", "combat": "cmb", "reward": "rew", "check": "chk", "rest": "rest",
         "shop": "shop", "stash": "stash", "branch": "?", "chapter_end": "END", "explore": "expl", "forge": "forge"}

def cond(t):
    c = []
    if not isinstance(t, dict):
        return ""
    if t.get("ifFlag"): c.append(t["ifFlag"])
    if t.get("ifNotFlag"): c.append("!" + t["ifNotFlag"])
    if t.get("ifItem"): c.append("item:%s%s" % (t["ifItem"], ("x%s" % t["ifCount"]) if t.get("ifCount") else ""))
    if t.get("ifGold"): c.append("gold>=%s" % t["ifGold"])
    return "{%s}" % ",".join(c) if c else ""

for cart in carts:
    main = os.path.join(cart_dir, cart, "%sMain.lua" % cart.replace("Cart", "C"))
    pre = cart.replace("Cart", "C")
    data_p = os.path.join(cart_dir, cart, pre + "Data.lua")
    chap_p = os.path.join(cart_dir, cart, pre + "Chapters.lua")
    map_p = os.path.join(cart_dir, cart, pre + "Map.lua")
    W("")
    W("## Cartucho %s" % cart)
    if os.path.exists(data_p):
        dsrc = rd(data_p)
        W("")
        W("Tablas de `%s` (linea):" % rel(data_p))
        tabs = re.findall(r"^%sData\.(\w+)\s*=" % pre, dsrc, re.M)
        tl = []
        for t in tabs:
            ln = dsrc.count("\n", 0, re.search(r"^%sData\.%s\s*=" % (pre, t), dsrc, re.M).start()) + 1
            val = lualit.find_assign(dsrc, "%sData.%s" % (pre, t))
            n = len(arr(val)) if isinstance(val, dict) else 0
            if t == "npcs" and isinstance(val, dict):
                n = len([k for k in val if k != "__line"])
            tl.append("%s :%d (%d)" % (t, ln, n))
        W(", ".join(tl))
        enemies = lualit.find_assign(dsrc, "%sData.enemies" % pre)
        if enemies:
            W("")
            W("Enemigos `id nombre lvl hp sprite([hN:]col,fila) [jefe]` (hN = hoja N, `sheet`):")
            W("")
            el = []
            for e in arr(enemies):
                el.append("%s %s L%s %shp (%s%s,%s)%s" % (e["id"], e["name"], e.get("level"), e.get("maxHealth"),
                          "h%s:" % e["sheet"] if e.get("sheet") else "", e.get("spriteCol", 0), e.get("spriteRow"),
                          " [jefe]" if isinstance(e.get("abilities"), dict) else ""))
            W("; ".join(el))
        npcs = lualit.find_assign(dsrc, "%sData.npcs" % pre)
        if npcs:
            W("")
            W("NPCs: " + "; ".join("%s=%s (%s,%s) oro %s" % (k, v["name"], v.get("spriteCol"), v.get("spriteRow"), v.get("gold"))
                                  for k, v in npcs.items() if k != "__line"))
        items = []
        for cat in ("weapons", "armor", "consumables", "misc"):
            for it in arr(lualit.find_assign(dsrc, "%sData.%s" % (pre, cat))):
                items.append(it)
        W("")
        W("Items: %d (sprites en Items.png por `spr`; lista completa en el archivo)." % len(items))
    if os.path.exists(map_p):
        mp = lualit.parse_return(rd(map_p))
        W("")
        W("Mapas (`%s`): " % rel(map_p))
        for mid, mm in mp["maps"].items():
            if mid == "__line":
                continue
            nodes = ", ".join("%s%s" % (n["id"], ">" + n["zoom"] if n.get("zoom") else "") for n in arr(mm["nodes"]))
            W("- `%s` (%s, %s col %s): %s" % (mid, mm["name"], mm["sheet"], mm.get("col"), nodes))
    if os.path.exists(chap_p):
        csrc = rd(chap_p)
        W("")
        W("Capitulos (`%s`, grafo en CHAPTERS.md):" % rel(chap_p))
        for i in range(0, 20):
            ch = lualit.find_assign(csrc, "%sChapters.CHAPTER_%d" % (pre, i))
            if not ch:
                continue
            ln = csrc.count("\n", 0, re.search(r"^%sChapters\.CHAPTER_%d\s*=" % (pre, i), csrc, re.M).start()) + 1
            ev = {k: v for k, v in ch["events"].items() if k != "__line"}
            el = ch["events"]["__line"]
            place_of = {}
            for pl, evs in (ch.get("places") or {}).items():
                if pl != "__line":
                    for e in arr(evs):
                        place_of[e] = pl
            phases = [ph for k, ph in (ch.get("phases") or {}).items() if k != "__line"]
            for ph in phases:
                for e in arr(ph.get("events")):
                    place_of.setdefault(e, ph.get("place"))
            hubs = {k: v for k, v in (ch.get("hubs") or {}).items() if k != "__line"}
            hz = {k: v for k, v in (ch.get("hazards") or {}).items() if k != "__line"}
            quests = arr(ch.get("quests"))
            flags_set = sorted({e["setFlag"] for e in ev.values() if isinstance(e.get("setFlag"), str)})
            ends = ["%s->cap%s:%s" % (k, e.get("nextChapter"), e.get("startEvent", 0)) for k, e in ev.items() if e.get("type") == "chapter_end"]
            W("- **%d %s** :%d, %d eventos, fases: %s; hubs: %s; peligros: %s; misiones: %s; finales: %s" % (
                i, ch["name"], ln, len(ev), ", ".join("%s/%s" % (p.get("name"), p.get("background")) for p in phases),
                ", ".join("%s=%s" % kv for kv in hubs.items()) or "-", ", ".join("%s=%s" % kv for kv in hz.items()) or "-",
                ", ".join("%s(%s/%s)" % (q["name"], q.get("start"), q.get("done")) for q in quests) or "-", ", ".join(ends) or "-"))
            C("")
            C("## Capitulo %d: %s (`%s` :%d)" % (i, ch["name"], rel(chap_p), ln))
            C("")
            C("Flags que pone: " + (", ".join(flags_set) or "-"))
            C("")
            cj = {}
            for eid in sorted(ev):
                e = ev[eid]
                t = e.get("type")
                parts = ["%s %s" % (eid, TYPES.get(t, t))]
                if place_of.get(eid):
                    parts.append("[%s]" % place_of[eid])
                if t == "decision":
                    parts.append("-> " + " | ".join('"%s"->%s%s' % (o.get("text"), o.get("nextEvent"), cond(o)) for o in arr(e.get("options"))))
                elif t == "branch":
                    parts.append("%s ? %s : %s" % (cond(e), e.get("onTrue"), e.get("onFalse")))
                elif t == "check":
                    parts.append("%s dc%s -> ok %s / ko %s" % (e.get("stat"), e.get("dc"), e.get("onPass"), e.get("onFail")))
                elif t == "combat":
                    ids = arr(e.get("enemyIds")) or [e.get("enemyId")]
                    parts.append("enemigos %s V%s D%s%s%s" % (ids, e.get("onVictory"), e.get("onDefeat"),
                                 (" F%s" % e["onFlee"]) if e.get("onFlee") is not None else "", " BOSS" if e.get("boss") else ""))
                elif t == "chapter_end":
                    parts.append("-> cap%s:%s" % (e.get("nextChapter"), e.get("startEvent", 0)))
                elif t == "explore":
                    grp = [arr(g.get("ids")) for g in arr(e.get("enemies"))]
                    parts.append("%s%% %s -> %s" % (e.get("chance", 50), grp, e.get("nextEvent")))
                else:
                    if e.get("nextEvent") is not None:
                        parts.append("-> %s" % e.get("nextEvent"))
                extra = []
                for k in ("npc", "trader"):
                    if e.get(k):
                        extra.append("%s:%s" % (k, e[k]))
                        break
                if e.get("items"): extra.append("items:" + ",".join(arr(e["items"])))
                if e.get("removeItems"): extra.append("quita:" + ",".join("%sx%s" % tuple(arr(r)) for r in arr(e["removeItems"])))
                if e.get("gold"): extra.append("oro:%s" % e["gold"])
                if e.get("exp"): extra.append("exp:%s" % e["exp"])
                if e.get("questStart"): extra.append("mision+:%s" % e["questStart"])
                if e.get("questDone"): extra.append("mision ok:%s" % e["questDone"])
                if e.get("reveal"): extra.append("revela:%s" % (e["reveal"] if isinstance(e["reveal"], str) else ",".join(arr(e["reveal"]))))
                if e.get("setFlag"): extra.append("+" + str(e["setFlag"]))
                c = cond(e) if t != "branch" else ""
                C("- " + " ".join(parts) + (" " + c if c else "") + ("  " + " ".join(extra) if extra else "") + "  :%s" % el.get(eid))
                cj[eid] = {"type": t, "line": el.get(eid), "place": place_of.get(eid),
                           "to": [v for v in [e.get(k) for k in ("nextEvent", "onVictory", "onDefeat", "onFlee", "onPass", "onFail", "onTrue", "onFalse")] if isinstance(v, int)]
                           + [o.get("nextEvent") for o in arr(e.get("options"))],
                           "setFlag": e.get("setFlag")}
            graph_json["chapters"]["%s/%d" % (cart, i)] = {"name": ch["name"], "line": ln, "events": cj}

os.makedirs(OUT, exist_ok=True)
with open(os.path.join(OUT, "GRAPH.md"), "w", encoding="utf-8", newline="\n") as fh:
    fh.write("\n".join(lines) + "\n")
with open(os.path.join(OUT, "FUNCTIONS.md"), "w", encoding="utf-8", newline="\n") as fh:
    fh.write("\n".join(fn_lines) + "\n")
with open(os.path.join(OUT, "CHAPTERS.md"), "w", encoding="utf-8", newline="\n") as fh:
    fh.write("\n".join(chap_lines) + "\n")
with open(os.path.join(OUT, "graph.json"), "w", encoding="utf-8", newline="\n") as fh:
    json.dump(graph_json, fh, ensure_ascii=False, separators=(",", ":"))
print("docs/graph: GRAPH.md %d, FUNCTIONS.md %d, CHAPTERS.md %d lineas" % (len(lines), len(fn_lines), len(chap_lines)))
