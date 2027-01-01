#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Drake Stapleton <drake@aienos.com>
# Atlas at the direction of Drake Stapleton
# Checks the 22 upstream .blood files, then compiles them into one program.
#   sh build.sh                      out/apple-blood for Apple Silicon (also builds from Linux)
#   TARGET=a64linux sh build.sh      the same engine for Linux, for its text and model tools
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd); cd "$ROOT"
OMC=$(sh get-omc.sh); T=${TARGET:-a64macos}; OUT=${OUT:-out/apple-blood}; mkdir -p "$(dirname "$OUT")"
sum() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
n=0
while read -r want path; do
  case "$want" in ''|\#*) continue ;; esac
  case "$path" in src/*) f=upstream/$path ;; pkg/gguf/*) f=upstream_gguf/${path##*/} ;; *) echo "FAIL unknown path $path" >&2; exit 1 ;; esac
  [ "$(sum "$f")" = "$want" ] || { echo "FAIL $f differs from upstream" >&2; exit 1; }
  n=$((n + 1))
done < UPSTREAM_SHA256.txt
[ "$n" -eq 22 ] || { echo "FAIL $n of 22 upstream files" >&2; exit 1; }
U=upstream/src
"$OMC" --mode blood --target "$T" --blood-pkg $U/package.blood \
  $U/chat.blood $U/demo.blood $U/enc_attn.blood $U/enc_attn_tail.blood $U/enc_matmul.blood $U/enc_matmul_pre.blood \
  $U/enc_ops.blood $U/gguf_loader.blood $U/graph.blood $U/kernel_api.blood $U/main.blood $U/metal.blood $U/model.blood \
  $U/sampler.blood $U/scheduler.blood $U/tokenizer.blood $U/unicode_tables.blood \
  upstream_gguf/gguf.blood upstream_gguf/gguf_kv.blood --out "$OUT"
chmod +x "$OUT"; echo "built $OUT for $T, $(wc -c < "$OUT" | tr -d ' ') bytes, from $n unmodified upstream files"
