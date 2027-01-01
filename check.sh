#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Drake Stapleton <drake@aienos.com>
# Atlas at the direction of Drake Stapleton
# Builds the engine and checks it. On a Mac it also opens the GPU and checks every Metal kernel.
# MODEL=/path/to/Llama-3.2-3B-Instruct-Q4_0.gguf sh check.sh also generates text on a Mac.
# Ends with APPLE_BLOOD_CHECK PASS.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd); cd "$ROOT"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT INT TERM
N=0; ok() { N=$((N + 1)); echo "PASS $*"; }; no() { echo "APPLE_BLOOD_CHECK FAIL $*" >&2; exit 1; }
OMC=$(sh get-omc.sh); export OMC
OUT=$T/app sh build.sh > "$T/o" 2>&1 || no "$(tail -2 "$T/o")"
ok "$(tail -1 "$T/o" | sed "s#$T/app#the engine#")"
OUT=$T/app2 sh build.sh > /dev/null; cmp -s "$T/app" "$T/app2" || no "two builds differ"
ok "a second build is identical"
cp upstream/src/sampler.blood "$T/keep"; restore() { cp "$T/keep" upstream/src/sampler.blood; rm -rf "$T"; }; trap restore EXIT INT TERM
echo >> upstream/src/sampler.blood
if OUT=$T/bad sh build.sh > /dev/null 2>&1; then no "a changed upstream file was accepted"; fi
cp "$T/keep" upstream/src/sampler.blood
ok "control: one changed upstream byte stops the build"
if [ "$(uname -s)" = Darwin ]; then
  [ "$(otool -L "$T/app" | tail -n +2 | awk '{print $1}')" = /usr/lib/libSystem.B.dylib ] || no "unexpected libraries"
  ok "links only libSystem"
  "$T/app" selfcheck > "$T/o" 2>&1 || no "Metal: $(tail -2 "$T/o")"
  ok "Metal self-check: $(tail -1 "$T/o")"
  GPU=PASS
  if [ -n "${MODEL:-}" ]; then
    "$T/app" generate "$MODEL" --prompt "The capital of France is" -n 16 --temp 0 --seed 1 > "$T/o" 2>&1 || no "generate: $(tail -2 "$T/o")"
    grep -q Paris "$T/o" || no "wrong text: $(tail -2 "$T/o")"
    ok "the model answers Paris"
  fi
else
  [ "$(od -An -tx4 -N4 "$T/app" | tr -d ' ')" = feedfacf ] || no "not a Mac program"
  ok "the output is a 64-bit Mac program"
  GPU=NOT_RUN
fi
echo "APPLE_BLOOD_CHECK PASS checks=$N metal=$GPU"
