import os, subprocess, glob
rf = os.environ["RUNFILES_DIR"] if "RUNFILES_DIR" in os.environ else os.environ["TEST_SRCDIR"]
mf = os.path.join(rf, "MANIFEST")
paths = {}
for line in open(mf):
    k, _, v = line.rstrip("\n").partition(" ")
    if k.endswith(("zzdbg/env_sh_test.exe", "zzdbg/probe_sh_test.exe")):
        paths[k.rsplit("/", 1)[1]] = v
print("PATHHEAD", os.environ["PATH"][:300])
for name, exe in sorted(paths.items()):
    r = subprocess.run([exe, "--print_launcher_command"], capture_output=True, text=True)
    print("LAUNCHCMD", name, repr((r.stdout + r.stderr)[:400]))
    r = subprocess.run([exe], capture_output=True, text=True)
    for l in (r.stdout + r.stderr).splitlines():
        print("RUN", name, l[:400])
