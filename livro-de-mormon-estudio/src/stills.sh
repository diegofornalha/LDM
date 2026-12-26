#!/bin/bash
# Quadros soltos: stills.sh <largura> <prefixo> <primeiro> <fim> <passo> [amostras]
set -euo pipefail
cd "$(dirname "$0")/.."
W=$1; TAG=$2; shift 2
mkdir -p build/stills
build/renderer "$W" 1 "$@" | ffmpeg -hide_banner -loglevel error -y -f rawvideo -pix_fmt rgba -s "${W}x$((W*16/9))" -i - -start_number 0 "build/stills/${TAG}%d.png"
