#!/bin/bash
# foto.sh <saida.png> <largura> <altura> <consulta>: fotografa pagina.html com o Chrome sem janela, fundo transparente.
# consulta: "quem=nefi&e=feliz" (recorte 820x1040) ou "nome=...&apoio=...&ref=...&cy=1390" (cartela 1080x1920)
set -euo pipefail
aqui=$(cd "$(dirname "$0")" && pwd)
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
perfil=$(mktemp -d)
url="file://$(python3 -I -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$aqui/pagina.html")?$4"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --no-first-run --user-data-dir="$perfil" --allow-file-access-from-files \
  --default-background-color=00000000 --virtual-time-budget=4000 --window-size="$2,$3" --screenshot="$1" "$url" >/dev/null 2>&1
rm -rf "$perfil"
[ -s "$1" ] && echo "→ $1"
