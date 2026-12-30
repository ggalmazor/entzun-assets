# Assets for Entzun

Files that [Entzun](https://entzun.ink), an app that plays an ebook and its
audiobook in sync, word by word, downloads or bundles and that need a stable,
pinned home: speech models it downloads, and programs its installers carry.
The sync runs on the reader's own device: on Android, Linux and Windows,
Entzun transcribes the narration with
[sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) models, decoding the
audiobook with FFmpeg on the desktop.

Most of those models come straight from sherpa-onnx's own releases. A model is
hosted here only when its upstream archive carries much more than the app
loads (fp32 weights next to the int8 ones, test recordings, training files),
so readers do not download hundreds of megabytes the app would throw away.
A program is hosted here when no upstream build is both small and pinned: the
Windows installer's FFmpeg is an audio-only build of FFmpeg's own release,
built here, a fiftieth the size of a full one.

**What this is:** release assets. A model asset holds a few files copied byte
for byte from an upstream archive, plus the model's licence and a short README
stating where they came from. A tool asset holds a program built from an
unmodified upstream source release by a script in this repository, which
rebuilds the same bytes, with its licence and a README giving the source and
the exact build configuration.

**What this is not:** code, a model zoo, new models, or a general-purpose
build of any program. Nothing here is trained, fine-tuned, converted or
quantised by Entzun, and no upstream source is changed. For other uses, take
the models and programs from their upstream projects.

## How the app uses these models

The app downloads a model the first time a book in that language is analysed,
not at install time. Its model catalogue pins each asset's URL, size and
SHA-256: the app hashes the archive as it downloads and installs nothing that
does not match. So an asset, once published, never changes; a new archive gets
a new release and a new catalogue entry in the app.

## Models

| Release | Languages | Upstream | Upstream archive and SHA-256 | Kept, and why | Asset size and SHA-256 | Licence |
|---|---|---|---|---|---|---|
| [zipformer-thai-2024-06-20](https://github.com/ggalmazor/entzun-assets/releases/tag/zipformer-thai-2024-06-20) | Thai | [icefall](https://github.com/k2-fsa/icefall) Zipformer transducer trained on GigaSpeech2 Thai by Yifan Yang ([model card](https://huggingface.co/yfyeung/icefall-asr-gigaspeech2-th-zipformer-2024-06-20)), exported to ONNX by sherpa-onnx | [sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2](https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2), 695 605 000 bytes, `48819951fc31dde9339d44b7a91c60be8e74f928f9959066a0a0827f400049da` | `encoder-epoch-12-avg-5.int8.onnx`, `decoder-epoch-12-avg-5.onnx`, `joiner-epoch-12-avg-5.int8.onnx`, `tokens.txt`: the int8 encoder and joiner with the fp32 decoder, the combination Entzun's research measured. Dropped: the fp32 encoder (592 MB) and joiner, the int8 decoder, `bpe.model` and the test recordings, which the app never reads. | 128 708 343 bytes (129 MB), `c8af923078fb3453ccfdab6081c56b1826274ce18e48ef9595f31fb29911d01c` | Apache License 2.0 (see [Licences](#licences)) |

## Tools

| Release | What | Upstream source and SHA-256 | Built with | Asset size and SHA-256 | Licence |
|---|---|---|---|---|---|
| [ffmpeg-9.1-audio-windows-x64-1](https://github.com/ggalmazor/entzun-assets/releases/tag/ffmpeg-9.1-audio-windows-x64-1) | `ffmpeg.exe` for Windows x64, audio only: FFmpeg's own decoders for MP4/M4A/M4B (AAC, ALAC, MP3, AC-3, E-AC-3, FLAC, Opus), MP3, WAV, AIFF, FLAC and Ogg (Vorbis, Opus), file and pipe only, no external libraries, no ffprobe or ffplay. 3.9 MB, against 110 MB for a full static build. | [ffmpeg-9.1.tar.xz](https://ffmpeg.org/releases/ffmpeg-9.1.tar.xz), signed by the FFmpeg release key, `1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433` | [tools/ffmpeg-windows](tools/ffmpeg-windows): Debian 13's mingw-w64 GCC in a pinned container; the configure line is in the asset's README | 1 794 225 bytes (1.8 MB), `1e582f2967f6c8106ef11e0fbd5cfc468c5bc0b7985b549ec14ef7e1513523b3` | GNU LGPL 2.1 or later (see [Licences](#licences)) |

## Licences

Each model and program keeps its own licence; the full texts are in
[licences/](licences) and inside each archive (`LICENSE` for a model,
`COPYING.LGPLv2.1` and `LICENSE.md` for FFmpeg). See [LICENSE](LICENSE) for the terms of
this repository's own text and scripts (Apache License 2.0).

**Zipformer Thai.** The model card on Hugging Face declares the Apache License
2.0, and sherpa-onnx is itself Apache 2.0. Neither the model repository nor the
sherpa-onnx archive ships a licence file or a NOTICE file; the `LICENSE` in the
archive is the standard Apache License 2.0 text, added by this repository.

The model was trained on [GigaSpeech2](https://huggingface.co/datasets/speechcolab/gigaspeech2).
That dataset's metadata is labelled Apache 2.0, but SpeechColab states it does
not own the copyright of the audio, and access to the audio is gated behind
terms that allow only non-commercial research and educational use. Those terms
bind people who download the audio; whether they carry over to a model trained
on it is a legal question that neither the model card nor the dataset answers,
and this repository does not try to. If that matters for your use, take advice
and contact the model's authors.

**FFmpeg.** FFmpeg is licensed under the GNU Lesser General Public License,
version 2.1 or later, unless GPL or nonfree parts are enabled. This build
enables none (no `--enable-gpl`, no `--enable-nonfree`, no external
libraries), so it is LGPL 2.1 or later. Its source is the unmodified release
tarball named above, and `tools/ffmpeg-windows/build.sh` rebuilds the binary
from it.

## Verify an asset

Each release carries `<asset>.sha256` next to the archive:

```sh
a=sherpa-onnx-zipformer-thai-int8-2024-06-20.tar.bz2
curl -LO https://github.com/ggalmazor/entzun-assets/releases/download/zipformer-thai-2024-06-20/$a
curl -LO https://github.com/ggalmazor/entzun-assets/releases/download/zipformer-thai-2024-06-20/$a.sha256
shasum -a 256 -c $a.sha256        # or: sha256sum -c $a.sha256
```

To check that the model files are the upstream ones, compare them with the
per-file hashes in the release notes, which match the files of the same names
in the upstream archive:

```sh
tar xjf $a
(cd sherpa-onnx-zipformer-thai-int8-2024-06-20 && shasum -a 256 *.onnx tokens.txt)
# 21ebb9302e1c72b352a4d14a4ae2cf0364dc741d1007dded5110e720b6e17ef4  decoder-epoch-12-avg-5.onnx
# 9ceb14519103b854bafb41b952ac0aaedc037825c9d5aa991a8849f93d8cfc7d  encoder-epoch-12-avg-5.int8.onnx
# 6ee983924b39ed7d5a57a57963daeaaeafcfc2095f0eae5bb0446fbba34842cf  joiner-epoch-12-avg-5.int8.onnx
# dd5fc99e7251a7dff28d459d812607c6dd4a3acfd248bdd8d869a5c251fc44f5  tokens.txt
```

For a tool, the build script is the check: it rebuilds the same zip from the
upstream source (see below), and `ffmpeg.exe -version` prints the configure
line given in the asset's README.

## Reproduce an asset

### FFmpeg for Windows

[tools/ffmpeg-windows/build.sh](tools/ffmpeg-windows/build.sh) rebuilds the
asset from FFmpeg's release tarball, byte for byte, on any machine with
Docker (x86-64, or with amd64 emulation):

```sh
tools/ffmpeg-windows/build.sh /tmp/ffmpeg-windows
# /tmp/ffmpeg-windows/out/ffmpeg-9.1-audio-windows-x64.zip
# 1794225
# 1e582f2967f6c8106ef11e0fbd5cfc468c5bc0b7985b549ec14ef7e1513523b3
```

It downloads the tarball and checks its SHA-256, builds the toolchain image
from the [Dockerfile](tools/ffmpeg-windows/Dockerfile) (a Debian image pinned
by digest, with packages from snapshot.debian.org at a fixed date), configures
with [configure-flags.txt](tools/ffmpeg-windows/configure-flags.txt), and
zips `ffmpeg.exe`, FFmpeg's licence files and a README with fixed times and
entry order. The linker writes no timestamp into the executable, and the
build runs at fixed paths with `SOURCE_DATE_EPOCH` set. Two builds from an
empty Docker cache gave the same zip.

### Models

[scripts/repackage.sh](scripts/repackage.sh) rebuilds an asset from its
upstream archive, byte for byte:

```sh
scripts/repackage.sh zipformer-thai-2024-06-20 /tmp/zipformer-thai
# /tmp/zipformer-thai/sherpa-onnx-zipformer-thai-int8-2024-06-20.tar.bz2
# 128708343
# c8af923078fb3453ccfdab6081c56b1826274ce18e48ef9595f31fb29911d01c
```

It downloads the upstream archive and checks its SHA-256, extracts only the
kept files, adds the model's `LICENSE` (from `licences/`) and `README.md` (from
`models/<release>/`), pins the entry order, times and ownership, and writes the
archive. In short, for Zipformer Thai:

```sh
u=sherpa-onnx-zipformer-thai-2024-06-20
n=sherpa-onnx-zipformer-thai-int8-2024-06-20
tar xjf $u.tar.bz2 $u/encoder-epoch-12-avg-5.int8.onnx $u/decoder-epoch-12-avg-5.onnx \
    $u/joiner-epoch-12-avg-5.int8.onnx $u/tokens.txt
mv $u $n
cp licences/zipformer-thai-LICENSE $n/LICENSE
cp models/zipformer-thai-2024-06-20/README.md $n/README.md
COPYFILE_DISABLE=1 tar --no-xattrs --no-mac-metadata --uid 0 --gid 0 --uname '' --gname '' \
    -cf - $n | bzip2 -9 > $n.tar.bz2
```

That short form yields the same files but not the same archive bytes, since
the bytes also depend on entry order and file times; the script fixes both. It
needs bsdtar (macOS's `tar`; `bsdtar` from libarchive-tools on Linux), because
GNU tar writes different headers. The published asset's SHA-256 is the
authoritative one: the app pins it.

## Adding a tool

1. Check the licence allows redistribution and record it in [LICENSE](LICENSE)
   and the Licences section; put its full text in `licences/`.
2. Write the build under `tools/<name>/`: a pinned source with its SHA-256, a
   pinned toolchain, and a script that writes the asset and its `.sha256`.
   Run it twice from a clean state: the hash must not change.
3. Publish a release tagged `<tool>-<upstream version>-<variant>-<n>`, not a
   pre-release, with the asset, its `.sha256` file and notes giving the
   source, the configuration, the size, the licence and how to verify.
4. Add a row to the Tools table, then pin the asset's URL and SHA-256 in the
   app (for the Windows installer, `app-desktop/packaging/windows/tools.json`).

## Adding a model

1. Check the upstream licence allows redistribution, and record the facts
   (licence, authors, training data terms) in [LICENSE](LICENSE) and the
   Licences section, saying plainly what is unclear.
2. Put the full upstream licence text, and any NOTICE file, in `licences/`.
3. Write `models/<release>/README.md`, the provenance file that goes inside
   the archive: upstream URL and SHA-256, kept files, model and licence.
4. Add a case to `scripts/repackage.sh` and run it twice: the hash must not
   change between runs.
5. Publish a release tagged `<model>-<upstream date>`, not a pre-release, with
   the archive, its `.sha256` file and notes giving provenance, per-file
   SHA-256, size, licence and how to verify.
6. Add a row to the table above, then pin the asset's URL, size and SHA-256 in
   the app's model catalogue.
