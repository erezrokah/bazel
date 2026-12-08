#!/usr/bin/env bash
echo "SHCOUNT $(env | wc -l) TEST_SRCDIR=[${TEST_SRCDIR:-}] ROOT=$(cygpath -m /) UNAME=$(uname -s)"
echo "SELF=$(cat /proc/$$/winexename 2>&1)"
echo "PATHHEAD=${PATH:0:400}"
exit 0
