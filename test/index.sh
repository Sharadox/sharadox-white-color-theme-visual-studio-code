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
check "license" "$(head -1 "$repository/LICENCA.md") $(grep -c "Licença Sharadox de Código Aberto, versão 0.1.0" "$repository/NOTICE.md")" "# Licença Sharadox de Código Aberto 1"
check "no old separator (U+2B1D)" "$(grep -rl $'\u2b1d' "$repository" --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=test | wc -l)" 0

# The theme: valid JSON with comments, valid colors, and none of the old values.
theme="$repository/source/sharadox/graphic/interface/visual/studio/code/white/light/color/style/index.json"
check "theme colors" "$(python3 -I - "$theme" <<'PYTHON'
import json, re, sys
text = open(sys.argv[1]).read()
# Remove // comments outside strings, then parse.
clean = re.sub(r'("(?:\\.|[^"\\])*")|//[^\n]*', lambda m: m.group(1) or "", text)
theme = json.loads(clean)
problems = []
colors = dict(theme["colors"])
for rule in theme.get("tokenColors", []):
    for key, value in rule.get("settings", {}).items():
        if key in ("foreground", "background"):
            colors["tokenColors " + rule.get("name", "?") + " " + key] = value
for key, value in colors.items():
    if not re.fullmatch(r"#([0-9A-Fa-f]{3,4}|[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})", value):
        problems.append(f"{key}: invalid color {value}")
    if value.upper() in ("#0000001A", "#555555"):
        problems.append(f"{key}: old value {value}")
print("; ".join(problems) or "valid")
PYTHON
)" valid

# The manifest: the package only contains the theme and its documents.
manifest="$(python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["publisher"], d["name"], d["license"])' "$repository/package.json")"
check "manifest" "$manifest" "Sharadox sharadox-white-color-theme-visual-studio-code SEE LICENSE IN LICENCA.md"
if [ ! -d "$repository/node_modules" ]; then
	(cd "$repository" && npm ci --silent --no-audit --no-fund)
fi
packaged="$(cd "$repository" && npx --no-install vsce ls 2>/dev/null | LC_ALL=C sort | tr '\n' ' ')"
check "packaged files" "$packaged" "CHANGELOG.md LICENCA.md LICENSE.md NOTICE.md README.md package.json source/sharadox/graphic/interface/display/icon/1x1/ratio/dimension/128x128/pixel/dimension/white/light/color/style/index.png source/sharadox/graphic/interface/visual/studio/code/white/light/color/style/index.json "
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
check "extension packages" "$(cd "$repository" && npx --no-install vsce package --out "$work/extension.vsix" > "$work/log" 2>&1 && echo yes || { cat "$work/log" >&2; echo no; })" yes

if [ "$failures" -eq 0 ]; then
	echo "All checks passed"
else
	echo "$failures check(s) failed"
	exit 1
fi
