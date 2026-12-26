#!/bin/bash
# render.sh previa|final <saída.mp4>: renderiza a tomada inteira (sem som) e codifica em H.264.
# Rode o build.sh antes da primeira vez ou depois de mudar o modelo.
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-previa}" in
 previa) W=360; S=4; CRF=17; PRESET=fast ;;
 final) W=1080; S=16; CRF=14; PRESET=medium ;;
 *) echo "uso: render.sh previa|final <saída.mp4>" >&2; exit 1 ;;
esac
OUT=${2:?diga o arquivo de saída}
[ -e "$OUT" ] && { echo "já existe: $OUT (versão nova é arquivo novo)" >&2; exit 1; }
N=$(awk '/const double DURACAO=/{sub(/.*=/,"");sub(/;.*/,"");print $0*30}' src/tomada.h)
H=$((W*16/9))
date '+%FT%T' | tee "${OUT%.mp4}.log"
build/renderer "$W" 1 0 "$N" 1 "$S" 2> >(tee -a "${OUT%.mp4}.log" >&2) | \
ffmpeg -loglevel error -y -xerror -f rawvideo -pixel_format rgba -video_size "${W}x${H}" -framerate 30 -i pipe:0 \
 -vf "scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p" \
 -color_primaries bt709 -color_trc bt709 -colorspace bt709 -color_range tv -c:v libx264 -preset "$PRESET" -crf "$CRF" \
 -profile:v high -movflags +faststart "build/parcial.mp4"
test "$(ffprobe -v error -select_streams v -show_entries stream=nb_frames -of csv=p=0 build/parcial.mp4)" = "$N"
mv build/parcial.mp4 "$OUT"
date '+%FT%T' | tee -a "${OUT%.mp4}.log"
