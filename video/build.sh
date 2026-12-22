#!/usr/bin/env bash
# Glas -> zvok -> slika -> končni MP4 v mapi out/. Uporaba: ./build.sh [v1 v2 v3]
set -euo pipefail; cd "$(dirname "$0")"; mkdir -p out
venv/bin/python vo.py; venv/bin/python mix.py
python3 -m http.server 8123 --bind 127.0.0.1 >/dev/null 2>&1 & trap "kill $!" EXIT; sleep 1
declare -A N=([v1]=1_planets_replace_moon [v2]=2_planets_fit_moon [v3]=3_moon_gets_closer)
for v in "${@:-v1 v2 v3}"; do for x in $v; do
  node render.js $x 0 2 & a=$!; node render.js $x 1 2 & b=$!; wait $a; wait $b
  printf "file 'seg_${x}_%s.mp4'\n" 0 1 > out/$x.txt
  ffmpeg -loglevel error -y -f concat -safe 0 -i <(sed "s#file '#file '$PWD/#" out/$x.txt) -i ${x}_mix.wav -c:v libx264 -preset medium -crf 19 -pix_fmt yuv420p -af loudnorm=I=-14:TP=-1.2:LRA=9 -ar 48000 -c:a aac -b:a 192k -movflags +faststart -shortest out/${N[$x]}.mp4; rm out/$x.txt
done; done
