#!/usr/bin/env bash
echo "0=$0"
echo "pwd=$(pwd)"
env | sort | grep -iE "^(RUNFILES|TEST_SRCDIR|TEST_WORKSPACE|TEST_BINARY|MSYS|BAZEL)" || true
echo "ENVCOUNT $(env | wc -l) ENVBYTES $(env | wc -c)"
env | awk -F= "{ print \"VAR \" \$1 \" \" length(\$0) }" | sort -k3 -n | tail -8
ls -la "$0"* 2>&1 | head
for v in RUNFILES_DIR RUNFILES_MANIFEST_FILE TEST_SRCDIR; do
  p="${!v:-}"; echo "$v=[$p] -d:$([[ -d $p ]] && echo y || echo n) -f:$([[ -f $p ]] && echo y || echo n)"
done
[[ -f "${RUNFILES_MANIFEST_FILE:-/nonexistent}" ]] && grep -m3 bash/runfiles "$RUNFILES_MANIFEST_FILE"
[[ -d "${TEST_SRCDIR:-/nonexistent}" ]] && ls "$TEST_SRCDIR" | head
exit 0
