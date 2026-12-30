# FFmpeg 9.1, audio only, for Windows x64

`ffmpeg.exe` here is FFmpeg 9.1 built by the Entzun project for its Windows
installer, which runs it to decode audiobooks for the speech recogniser. It
is built from FFmpeg's unmodified release tarball with only FFmpeg's own
audio components: no external libraries, no video, no network.

- Source: https://ffmpeg.org/releases/ffmpeg-9.1.tar.xz
- Source SHA-256: `1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433`
  (signed upstream by the FFmpeg release key, fingerprint
  `FCF9 86EA 15E6 E293 A564 4F10 B432 2F04 D676 58D8`, in
  `ffmpeg-9.1.tar.xz.asc` beside the tarball)
- Licence: GNU Lesser General Public License, version 2.1 or later. The build
  enables nothing GPL or nonfree (no `--enable-gpl`, no `--enable-nonfree`),
  so it is LGPL as FFmpeg's `LICENSE.md` explains; the licence text is
  `COPYING.LGPLv2.1`.
- Built with: Debian 13's mingw-w64 GCC (`gcc-mingw-w64-x86-64-win32`), from
  `debian:trixie-20261218-slim` pinned by digest with packages from
  snapshot.debian.org at 2026-12-18. Static: the executable needs no DLL
  beyond Windows' own.
- Recipe: `tools/ffmpeg-windows/` in https://github.com/ggalmazor/entzun-assets
  (`build.sh`, `Dockerfile`, `configure-flags.txt`). Running `build.sh`
  rebuilds this exact zip, byte for byte.

What it reads: MP4/M4A/M4B (AAC, ALAC, MP3, AC-3, E-AC-3, FLAC, Opus), MP3,
raw AAC, AC-3 and E-AC-3, WAV and Wave64, AIFF/AIFC, FLAC, and Ogg (Vorbis,
Opus, FLAC), from files and pipes. What it writes, which the app and its
tests need: raw 32-bit float, WAV, MP4/M4A, FLAC, and AAC, FLAC or PCM audio
in them, from files or FFmpeg's `sine` and `aevalsrc` test sources.
