#!/bin/bash
# Desenha o atlas das páginas e compila o renderizador. Rode da pasta do projeto.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build renders
if [ ! -s build/atlas.rgba ] || [ src/paginas.swift -nt build/atlas.rgba ] || [ src/versiculo-1ne1-1.txt -nt build/atlas.rgba ]; then
 swift src/paginas.swift src/arte/nefi.png src/versiculo-1ne1-1.txt build/atlas.rgba build/atlas-previa.png
fi
clang++ -O3 -ffast-math -std=c++17 -fobjc-arc -framework Metal -framework Foundation src/render.mm -o build/renderer
