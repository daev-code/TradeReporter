"""Simulated checks (not in game). Unknown globals, C_ functions, widget methods, templates and events are errors;
the known ones are listed in client_names.txt."""
import re, sys, pathlib
import lupa.lua51 as lupa
T = pathlib.Path(__file__).resolve().parent
rd = lambda p: p.read_text(encoding="utf-8-sig")
NAMES={k:set(v.split()) for k,v in re.findall(r"^\[(\w+)\]\n(.*?)(?=^\[|\Z)",(T/"client_names.txt").read_text(encoding="utf-8"),re.M|re.S)}
events, methods, nsfuncs, words = (NAMES[k] for k in ("events", "methods", "functions", "globals"))

def client():
    L = lupa.LuaRuntime(unpack_returned_tuples=True)
    L.globals().py_event = lambda e: e in events
    L.globals().py_method = lambda m: m in methods
    L.globals().py_ns = lambda m: m in nsfuncs
    L.execute(rd(T / "mock.lua"))
    return L
def load(L, addon, sv=None):
    d = T.parent / addon
    if sv: L.execute(rd(sv))
    ns = L.table()
    run = L.eval("function(s, n, a, t) local f, e = loadstring(s, n); if not f then error(e, 0) end; setfenv(f, ENV); return f(a, t) end")
    toc = [l.strip() for l in rd(d / (addon + ".toc")).splitlines() if l.strip() and not l.startswith("#")]
    for f in toc: run(rd(d / f), "@" + f, addon, ns)
    L.globals().NS = ns
    L.execute('fire("ADDON_LOADED", "%s") fire("PLAYER_LOGIN")' % addon)
fails = 0
seen_g = set()
LUA = set("ipairs pairs select type tostring tonumber math string table unpack error time date pcall _G strtrim hooksecurefunc".split())
for addon in ("TradeReporter",):
    body = rd(T / (addon + ".test.lua"))
    for name, code in re.findall(r"^--# (.+)\n((?:(?!--#).*\n?)*)", body, re.M):
        L = client()
        sv = T / "saved" / (addon + ".lua")
        try:
            if "@nosv" in name: sv = None
            load(L, addon, sv if sv and sv.exists() else None)
            L.execute(code)
            res = "ok"
        except Exception as e: res, fails = "FAIL " + str(e).splitlines()[0], fails + 1
        for g in L.eval("(function() local s = '' for k in pairs(USED) do s = s .. k .. ' ' end return s end)()").split():
            if g not in words and g not in nsfuncs and g not in LUA: print("   not in client_names.txt:", g) if (g not in seen_g) else 0; seen_g.add(g)
        print(f"{addon}: {name}: {res}")
print("FAILED" if fails else "ALL PASSED", fails)
sys.exit(fails > 0)
