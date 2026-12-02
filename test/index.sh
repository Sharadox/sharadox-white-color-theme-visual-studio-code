#!/usr/bin/env bash

# Repository checks (run by the "Verify" job and locally).

set -euo pipefail

repository="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
failures=0

check() {
	if [ "$2" = "$3" ]; then
		printf 'ok   %s\n' "$1"
	else
		printf 'FAIL %s\n     expected: %s\n     actual:   %s\n' "$1" "$3" "$2"
		failures=$((failures + 1))
	fi
}

for file in LICENCA.md LICENSE.md NOTICE.md README.md; do
	check "$file exists" "$([ -s "$repository/$file" ] && echo yes || echo no)" yes
done
check "no old separator (U+2B1D)" "$(grep -rl $'\u2b1d' "$repository" --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=test | wc -l)" 0

if [ "$failures" -eq 0 ]; then
	echo "All checks passed"
else
	echo "$failures check(s) failed"
	exit 1
fi
