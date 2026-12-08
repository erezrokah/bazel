import os, subprocess
print("RAWHAS TEST_SRCDIR", "TEST_SRCDIR" in os.environ, "MSYSTEM", os.environ.get("MSYSTEM"))
print("PATHHEAD", os.environ["PATH"][:300])
bashes = {
    "gitusr": r"C:\Program Files\Git\usr\bin\bash.exe",
    "gitbin": r"C:\Program Files\Git\bin\bash.exe",
    "msys64": r"C:\msys64\usr\bin\bash.exe",
}
cmd = 'echo "n=$(env | wc -l) srcdir=${TEST_SRCDIR:+set} home=$HOME msystem=${MSYSTEM:-} uname=$(uname -s)"'
def run(label, exe, extra=None, drop=()):
    env = dict(os.environ)
    for d in drop:
        env.pop(d, None)
    env.update(extra or {})
    try:
        r = subprocess.run([exe, "-c", cmd], env=env, capture_output=True, text=True, timeout=60)
        print("PROBE", label, "->", (r.stdout + r.stderr).strip()[:300])
    except Exception as e:
        print("PROBE", label, "-> EXC", e)
for k, b in bashes.items():
    run(k, b)
run("gitusr+MSYSTEM=MINGW64", bashes["gitusr"], {"MSYSTEM": "MINGW64"})
run("gitusr+MSYSTEM=MSYS", bashes["gitusr"], {"MSYSTEM": "MSYS"})
run("gitusr-HOME", bashes["gitusr"], drop=("HOME",))
run("gitusr+HOME=C:/Users", bashes["gitusr"], {"HOME": "C:/Users"})
for name in sorted(os.environ):
    if name in ("PATH", "SYSTEMROOT", "SYSTEMDRIVE"):
        continue
    env_one = {"PATH": os.environ["PATH"], "SYSTEMROOT": os.environ.get("SYSTEMROOT", ""), name: os.environ[name]}
    r = subprocess.run([bashes["gitusr"], "-c", 'env | wc -l'], env=env_one, capture_output=True, text=True, timeout=60)
    print("ONEVAR", name, "->", r.stdout.strip(), r.stderr.strip()[:100])
