#!/bin/sh
# Rebuild a model archive hosted by this repository from its upstream archive.
#
#   scripts/repackage.sh zipformer-thai-2024-06-20 [WORKDIR]
#
# Downloads the upstream archive into WORKDIR (default: a new temporary
# directory), checks its SHA-256, keeps only the files the app loads, adds
# the model's LICENSE and README.md from this repository and writes
# WORKDIR/<asset>.tar.bz2, then prints its SHA-256.
#
# Needs bsdtar (macOS's tar; `apt install libarchive-tools` on Debian and
# Ubuntu), bzip2, curl and shasum or sha256sum. GNU tar writes different
# headers, so its output never matches the published bytes.
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)
model=${1:?usage: $0 MODEL [WORKDIR]}
work=${2:-$(mktemp -d)}

case $model in
zipformer-thai-2024-06-20)
  url=https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2
  upstream_sha256=48819951fc31dde9339d44b7a91c60be8e74f928f9959066a0a0827f400049da
  upstream_dir=sherpa-onnx-zipformer-thai-2024-06-20
  asset=sherpa-onnx-zipformer-thai-int8-2024-06-20
  licence=$repo/licences/zipformer-thai-LICENSE
  # Archive entries, in this order. The model files keep their upstream
  # times; the directory, LICENSE and README.md carry this fixed time.
  files="LICENSE tokens.txt README.md decoder-epoch-12-avg-5.onnx joiner-epoch-12-avg-5.int8.onnx encoder-epoch-12-avg-5.int8.onnx"
  kept="encoder-epoch-12-avg-5.int8.onnx decoder-epoch-12-avg-5.onnx joiner-epoch-12-avg-5.int8.onnx tokens.txt"
  stamp=1798621229   # 2026-12-30 09:00:29 UTC
  ;;
*)
  echo "unknown model: $model" >&2; exit 2 ;;
esac

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
tar=tar; command -v bsdtar >/dev/null && tar=bsdtar
$tar --version | grep -q bsdtar || { echo "needs bsdtar" >&2; exit 1; }

mkdir -p "$work"; cd "$work"
up=$(basename "$url")
[ -f "$up" ] || curl -fL -o "$up" "$url"
[ "$(sha256 "$up")" = "$upstream_sha256" ] || { echo "upstream SHA-256 mismatch" >&2; exit 1; }

rm -rf "$upstream_dir" "$asset"
set --; for f in $kept; do set -- "$@" "$upstream_dir/$f"; done
$tar -xjf "$up" "$@"
mv "$upstream_dir" "$asset"
cp "$licence" "$asset/LICENSE"
cp "$repo/models/$model/README.md" "$asset/README.md"
chmod 755 "$asset"; chmod 644 "$asset"/*
t=$(date -u -r "$stamp" +%Y%m%d%H%M.%S 2>/dev/null || date -u -d "@$stamp" +%Y%m%d%H%M.%S)
TZ=UTC touch -t "$t" "$asset" "$asset/LICENSE" "$asset/README.md"

{ echo "$asset"; for f in $files; do echo "$asset/$f"; done; } |
  COPYFILE_DISABLE=1 $tar --no-recursion --no-xattrs --no-mac-metadata --no-acls --no-fflags \
    --uid 0 --gid 0 --uname '' --gname '' --format ustar -cf - -T - |
  bzip2 -9 > "$asset.tar.bz2"

echo "$work/$asset.tar.bz2"
wc -c < "$asset.tar.bz2" | tr -d ' '
sha256 "$asset.tar.bz2"
