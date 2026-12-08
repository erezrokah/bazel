import ctypes, os
k = ctypes.windll.kernel32
k.GetEnvironmentStringsW.restype = ctypes.c_void_p
p = k.GetEnvironmentStringsW()
entries = []
off = 0
while True:
    s = ctypes.wstring_at(p + off * 2)
    if not s:
        break
    entries.append(s)
    off += len(s) + 1
print("RAWCOUNT", len(entries), "RAWCHARS", off)
for e in entries:
    name, _, val = e.partition("=") if not e.startswith("=") else ("=" + e[1:].partition("=")[0], "", e[1:].partition("=")[2])
    shown = val if len(val) < 160 else val[:160] + "...(%d)" % len(val)
    print("RAW %r = %r" % (name, shown))
