#!/usr/bin/env bash
set -euo pipefail

src=$(cd "$(dirname "$0")" && pwd)
spin -V
gcc --version | head -n 1
out=$(mktemp -d "${TMPDIR:-/tmp}/hw5-spin.XXXXXX")
echo "Модели, логи и трасса: $out"

for mode in original fixed; do
    mkdir "$out/$mode"
    cd "$out/$mode"
    cp "$src/protocol.pml" .
    flags=()
    if [[ $mode == original ]]; then flags=(-DALLOW_WAIT); fi
    spin "${flags[@]}" -a protocol.pml > generate.log
    gcc -O2 -o pan pan.c

    for prop in no_error request_first reset_first response ready_again; do
        log="$prop.log"
        ./pan -a -b -m10000 -w16 -N "$prop" > "$log" 2>&1
        expected=0
        if [[ $mode == original && $prop == response ]]; then expected=1; fi
        if ! grep -Eq "errors: +$expected$" "$log"; then
            cat "$log" >&2
            exit 1
        fi
        if [[ $expected == 1 ]]; then
            grep -q 'acceptance cycle' "$log"
            ./pan -r -N "$prop" > "$prop.trace" 2>&1
            grep -q 'START OF CYCLE' "$prop.trace"
        fi
        echo "$mode/$prop — errors: $expected"
    done
done
