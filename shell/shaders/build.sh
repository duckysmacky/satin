#!/usr/bin/env bash
# Bakes the shaders. Needs qt6-shadertools; the results are committed.
cd "$(dirname "$0")" || exit 1
for f in *.frag; do /usr/lib/qt6/bin/qsb --glsl "300 es,130,150" -o "$f.qsb" "$f" || exit 1; done
