import ctypes, os, sys, glob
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
    print("RAW", e[:300])
import shutil
print("WHICH bash:", shutil.which("bash"))
