#!/usr/bin/env bash
echo "SHCOUNT $(env | wc -l)"
env | cut -d= -f1 | sort | tr '\n' ' '; echo
echo "TEST_SRCDIR=[${TEST_SRCDIR:-}] RUNFILES_MANIFEST_FILE=[${RUNFILES_MANIFEST_FILE:-}]"
exit 0
