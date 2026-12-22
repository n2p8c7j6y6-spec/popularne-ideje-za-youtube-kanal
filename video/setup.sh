#!/usr/bin/env bash
# Prenese glasovni model, teksture planetov in odvisnosti. Potrebuje: node, python3, ffmpeg, curl, pisavo Inter.
set -euo pipefail; cd "$(dirname "$0")"
npm ci
command -v node >/dev/null && node -e "require('playwright')" 2>/dev/null || { npm i --no-save playwright && npx playwright install chromium; }
python3 -m venv venv && venv/bin/pip -q install -r requirements.txt
mkdir -p assets/kokoro tex
for f in kokoro-v1.0.onnx voices-v1.0.bin; do [ -s assets/kokoro/$f ] || curl -fL -o assets/kokoro/$f https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/$f; done
# Teksture: Solar System Scope, CC BY 4.0
get(){ [ -s "tex/$2" ] || curl -fL -o "tex/$2" "https://www.solarsystemscope.com/textures/download/2k_$1"; }
for p in moon mercury mars jupiter saturn uranus neptune sun; do get $p.jpg $p.jpg; done
get venus_atmosphere.jpg venus-atmosphere.jpg; get earth_daymap.jpg earth-day.jpg; get earth_nightmap.jpg earth-night.jpg
get earth_clouds.jpg earth-clouds.jpg; get saturn_ring_alpha.png saturn-rings.png
