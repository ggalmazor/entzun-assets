#!/bin/sh
# Build the audio-only ffmpeg.exe for Windows x64 that Entzun's Windows
# installer carries, and the release asset holding it.
#
#   tools/ffmpeg-windows/build.sh [WORKDIR]
#
# Downloads FFmpeg's release tarball into WORKDIR (default: a new temporary
# directory) and checks its SHA-256, builds the toolchain image from the
# Dockerfile beside this script, cross-compiles ffmpeg.exe in it with the
# flags in configure-flags.txt, and writes WORKDIR/<asset>.zip and
# WORKDIR/<asset>.zip.sha256, then prints the asset's size and SHA-256.
#
# Needs docker (or podman as `docker`), curl and sha256sum or shasum. The
# build is bit-for-bit reproducible: the same inputs give the same ffmpeg.exe
# and the same zip, on any machine (see README.md, "Reproduce").
set -eu

here=$(cd "$(dirname "$0")" && pwd)
work=${1:-$(mktemp -d)}

version=9.1
url=https://ffmpeg.org/releases/ffmpeg-$version.tar.xz
source_sha256=1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433
asset=ffmpeg-$version-audio-windows-x64
image=entzun-ffmpeg-windows-toolchain:trixie-20261218
stamp=1798621229   # 2026-12-30 09:00:29 UTC: every file time in the zip

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }

mkdir -p "$work"; work=$(cd "$work" && pwd)
tarball=$work/ffmpeg-$version.tar.xz
[ -f "$tarball" ] || curl -fL -o "$tarball" "$url"
[ "$(sha256 "$tarball")" = "$source_sha256" ] || { echo "source SHA-256 mismatch" >&2; exit 1; }

docker build --platform linux/amd64 -t "$image" "$here"

rm -rf "$work/out"; mkdir -p "$work/out"
# Everything below runs in the container, at fixed paths, with a fixed time,
# locale and umask, so nothing of the machine it runs on gets into the bytes.
docker run --rm --platform linux/amd64 \
  -e SOURCE_DATE_EPOCH=$stamp -e TZ=UTC -e LC_ALL=C.UTF-8 \
  -e VERSION=$version -e ASSET=$asset -e STAMP=$stamp \
  -v "$tarball:/src/ffmpeg.tar.xz:ro" \
  -v "$here:/recipe:ro" \
  -v "$work/out:/dist" \
  "$image" sh -euc '
    umask 022
    mkdir -p /build && cd /build
    tar -xJf /src/ffmpeg.tar.xz
    cd ffmpeg-$VERSION
    set --; while IFS= read -r flag; do [ -n "$flag" ] && set -- "$@" "$flag"; done < /recipe/configure-flags.txt
    ./configure "$@" > /dist/configure.log 2>&1 || { tail -40 /dist/configure.log; exit 1; }
    make -j"$(nproc)" > /dist/make.log 2>&1 || { tail -60 /dist/make.log; exit 1; }
    make install > /dev/null
    x86_64-w64-mingw32-strip --strip-all /out/bin/ffmpeg.exe

    pkg=/pkg/$ASSET; mkdir -p "$pkg"
    cp /out/bin/ffmpeg.exe "$pkg/"
    cp COPYING.LGPLv2.1 LICENSE.md "$pkg/"
    {
      cat /recipe/README.md
      echo
      echo "## Configure"
      echo
      echo "\`\`\`"
      echo "./configure $(tr "\n" " " < /recipe/configure-flags.txt | sed "s/ *\$//")"
      echo "\`\`\`"
      echo
      echo "As ffmpeg -version prints it:"
      echo
      echo "\`\`\`"
      echo "configuration: $(grep "^#define FFMPEG_CONFIGURATION" config.h | sed "s/^#define FFMPEG_CONFIGURATION \"//; s/\"\$//")"
      echo "\`\`\`"
    } > "$pkg/README.md"
    chmod 755 "$pkg"; chmod 644 "$pkg"/*
    find "$pkg" -exec touch -h -d "@$STAMP" {} +
    cd /pkg
    rm -f /dist/$ASSET.zip
    # Entries in a fixed order, no extra attributes, no directory entries.
    printf "%s\n" "$ASSET/COPYING.LGPLv2.1" "$ASSET/LICENSE.md" "$ASSET/README.md" "$ASSET/ffmpeg.exe" |
      zip -X -D -9 -q /dist/$ASSET.zip -@
    cp "$pkg/README.md" /dist/README.md
  '

cd "$work/out"
echo "$(sha256 "$asset.zip")  $asset.zip" > "$asset.zip.sha256"
echo "$work/out/$asset.zip"
wc -c < "$asset.zip" | tr -d ' '
cut -d' ' -f1 "$asset.zip.sha256"
