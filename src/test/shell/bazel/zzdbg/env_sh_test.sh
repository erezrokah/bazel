#!/usr/bin/env bash
echo "SHCOUNT $(env | wc -l)"
env | cut -d= -f1 | sort | tr '\n' ' '; echo
echo "TEST_SRCDIR=[${TEST_SRCDIR:-}] RUNFILES_MANIFEST_FILE=[${RUNFILES_MANIFEST_FILE:-}]"
echo "BASH=$BASH ROOT=$(cygpath -m / 2>&1) UNAME=$(uname -a 2>&1)"
echo "PPID=$PPID PARENT=$(cat /proc/$PPID/exename 2>&1) PARENTWIN=$(cat /proc/$PPID/winexename 2>&1)"
for p in $(ps -W 2>/dev/null | head -0); do :; done
ps -ef 2>&1 | head -20
echo "PARAMS:"; od -c "${0}.exe-0.params" 2>/dev/null | head -20
exit 0
