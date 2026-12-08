#!/usr/bin/env bash
echo "SHCOUNT $(env | wc -l) TEST_SRCDIR=[${TEST_SRCDIR:-}] ROOT=$(cygpath -m /) UNAME=$(uname -s)"
echo "LAUNCHINFO: $(tail -c 1200 "$0.exe" | tr -c '[:print:]' '.' | tr -s '.')"
exit 0
