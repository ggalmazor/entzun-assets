# Speech models for Entzun

Speech models repackaged for [Entzun](https://entzun.ink), an app that plays an
ebook and its audiobook in sync, word by word. The sync runs on the reader's
own device: on Android, Linux and Windows, Entzun transcribes the narration
with [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) models.

Most of those models come straight from sherpa-onnx's own releases. A model is
hosted here only when its upstream archive carries much more than the app
loads (fp32 weights next to the int8 ones, test recordings, training files),
so readers do not download hundreds of megabytes the app would throw away.

**What this is:** release assets, each an archive holding a few files copied
byte for byte from an upstream archive, plus the model's licence and a short
README stating where they came from.

**What this is not:** code, a model zoo, or new models. Nothing here is
trained, fine-tuned, converted or quantised by Entzun. For other uses, take the
models from their upstream projects.

## How the app uses these models

The app downloads a model the first time a book in that language is analysed,
not at install time. Its model catalogue pins each asset's URL, size and
SHA-256: the app hashes the archive as it downloads and installs nothing that
does not match. So an asset, once published, never changes; a new archive gets
a new release and a new catalogue entry in the app.

## Models

| Release | Languages | Upstream | Upstream archive and SHA-256 | Kept, and why | Asset size and SHA-256 | Licence |
|---|---|---|---|---|---|---|
| [zipformer-thai-2024-06-20](https://github.com/ggalmazor/entzun-models/releases/tag/zipformer-thai-2024-06-20) | Thai | [icefall](https://github.com/k2-fsa/icefall) Zipformer transducer trained on GigaSpeech2 Thai by Yifan Yang ([model card](https://huggingface.co/yfyeung/icefall-asr-gigaspeech2-th-zipformer-2024-06-20)), exported to ONNX by sherpa-onnx | [sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2](https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2), 695 605 000 bytes, `48819951fc31dde9339d44b7a91c60be8e74f928f9959066a0a0827f400049da` | `encoder-epoch-12-avg-5.int8.onnx`, `decoder-epoch-12-avg-5.onnx`, `joiner-epoch-12-avg-5.int8.onnx`, `tokens.txt`: the int8 encoder and joiner with the fp32 decoder, the combination Entzun's research measured. Dropped: the fp32 encoder (592 MB) and joiner, the int8 decoder, `bpe.model` and the test recordings, which the app never reads. | 128 708 343 bytes (129 MB), `c8af923078fb3453ccfdab6081c56b1826274ce18e48ef9595f31fb29911d01c` | Apache License 2.0 (see [Licences](#licences)) |

## Licences

Each model keeps its own licence; the full texts are in [licences/](licences)
and inside each archive as `LICENSE`. See [LICENSE](LICENSE) for the terms of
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

## Verify an asset

Each release carries `<asset>.sha256` next to the archive:

```sh
a=sherpa-onnx-zipformer-thai-int8-2024-06-20.tar.bz2
curl -LO https://github.com/ggalmazor/entzun-models/releases/download/zipformer-thai-2024-06-20/$a
curl -LO https://github.com/ggalmazor/entzun-models/releases/download/zipformer-thai-2024-06-20/$a.sha256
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

## Reproduce an asset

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
