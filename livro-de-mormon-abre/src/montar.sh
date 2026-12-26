#!/bin/bash
# Junta os quadros num mp4 e põe as legendas por cima.
# uso: montar.sh <pasta dos quadros q0000.png...> <legendas.txt> <saida.mp4> [pasta de trabalho]
set -euo pipefail
quadros=$1; legendas=$2; saida=$3; trab=${4:-$(dirname "$saida")/.trab}
aqui=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$trab"
larg=$(ffprobe -v error -select_streams v:0 -show_entries stream=width -of csv=p=0 "$quadros/q0000.png")
alt=$((larg*16/9))
n=$(ls "$quadros" | grep -c '^q[0-9]*\.png$')
dur=$(echo "$n / 30" | bc -l)
args=(); fc=""; ant="0:v"; i=0
enc() { python3 -I -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$1"; }
while IFS='|' read -r entra sai nome apoio ref cy; do
  case "$entra" in ''|\#*) continue;; esac
  i=$((i+1))
  bash "$aqui/elenco/foto.sh" "$trab/cartela$i.png" 1080 1920 "nome=$(enc "$nome")&apoio=$(enc "$apoio")&ref=$(enc "$ref")&cy=${cy:-1390}" >/dev/null </dev/null
  args+=(-loop 1 -framerate 30 -t "$dur" -i "$trab/cartela$i.png")
  fo=$(echo "$sai - 0.35" | bc -l)
  fc+="[$i:v]format=rgba,scale=$larg:$alt:flags=lanczos,fade=t=in:st=$entra:d=0.35:alpha=1,fade=t=out:st=$fo:d=0.35:alpha=1[c$i];"
  fc+="[$ant][c$i]overlay=0:0:enable='between(t,$entra,$sai)'[v$i];"
  ant="v$i"
done < "$legendas"
if [ -z "$fc" ]; then mapa=(-map 0:v); else mapa=(-filter_complex "${fc%;}" -map "[$ant]"); fi
ffmpeg -v error -y -framerate 30 -start_number 0 -i "$quadros/q%04d.png" ${args[@]+"${args[@]}"} "${mapa[@]}" \
  -c:v libx264 -preset slow -crf 15 -pix_fmt yuv420p -r 30 -t "$dur" -movflags +faststart "$saida"
