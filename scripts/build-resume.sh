#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sed '/<!-- web-only-start -->/,/<!-- web-only-end -->/d' README.md > "$work/resume.md"
pandoc --from=gfm --to=html5 --standalone --metadata title='Anton Buyanovski — Résumé' "$work/resume.md" -o "$work/resume.html"
python3 - "$work/resume.html" <<'PY'
import re, sys
from pathlib import Path
p = Path(sys.argv[1]); s = p.read_text(); s = re.sub(r'<header id="title-block-header">.*?</header>', '', s, flags=re.S); p.write_text(s)
PY
python3 - "$work/resume.html" <<'PY'
import re, sys
from pathlib import Path
p = Path(sys.argv[1]); s = p.read_text(); s = re.sub(r'<style>.*?</style>', '', s, flags=re.S); p.write_text(s)
PY
weasyprint -q -s scripts/resume.css "$work/resume.html" dist/Anton-Buyanovski-Resume.pdf
