#!/bin/bash
echo "LAUNCHED_BASH=$(cat /proc/$$/winexename 2>&1) ROOT=$(cygpath -m /) PATHHEAD=${PATH:0:300}"
echo "ENV_BASH_RESOLVES_TO=$(command -v bash) -> $(cygpath -w "$(command -v bash)")"
