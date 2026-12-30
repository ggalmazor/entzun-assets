# Speech models for Entzun

Speech models redistributed for the Entzun app. Entzun syncs an ebook with
its audiobook by transcribing the narration on the reader's own device; on
Android, Linux and Windows it does that with [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx)
models, downloaded on demand the first time a book in that language is synced.
Most come straight from sherpa-onnx's own release. A model is hosted here only
when its upstream archive carries much more than the app uses, so readers do
not download hundreds of megabytes the app throws away.

This repository holds no code. Each model is a release asset, byte for byte
the upstream files, with its licence beside it (see [LICENSE](LICENSE)).

## Models

| Release | Languages | Upstream | Upstream archive and SHA-256 | Kept, and why | Asset size | Licence |
|---|---|---|---|---|---|---|
| [zipformer-thai-2024-06-20](https://github.com/ggalmazor/entzun-models/releases/tag/zipformer-thai-2024-06-20) | Thai | icefall Zipformer transducer trained on GigaSpeech2 Thai by Yifan Yang ([model card](https://huggingface.co/yfyeung/icefall-asr-gigaspeech2-th-zipformer-2024-06-20)), exported by sherpa-onnx | [sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2](https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2), 695 605 000 bytes, `48819951fc31dde9339d44b7a91c60be8e74f928f9959066a0a0827f400049da` | `encoder-epoch-12-avg-5.int8.onnx`, `decoder-epoch-12-avg-5.onnx`, `joiner-epoch-12-avg-5.int8.onnx`, `tokens.txt`: the int8 encoder and joiner with the fp32 decoder, the combination Entzun's research measured. Dropped: the fp32 encoder and joiner (about 600 MB), the int8 decoder, `bpe.model` and the test recordings, which the app never reads. | 128 714 188 bytes (129 MB), `6e9796742ec63132aa41e01350e998403c75f35d674c9b74738c397dbb3d162e` | Apache License 2.0 |

## How an asset is made

Zipformer Thai, reproducible from the upstream archive (macOS `tar` shown; GNU
`tar` takes `--owner=0 --group=0` for the four ownership flags):

```sh
curl -LO https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2
shasum -a 256 sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2   # 48819951…49da
u=sherpa-onnx-zipformer-thai-2024-06-20
n=sherpa-onnx-zipformer-thai-int8-2024-06-20
tar xjf $u.tar.bz2 $u/encoder-epoch-12-avg-5.int8.onnx $u/decoder-epoch-12-avg-5.onnx \
    $u/joiner-epoch-12-avg-5.int8.onnx $u/tokens.txt
mv $u $n
cp licences/zipformer-thai-LICENSE $n/LICENSE    # the Apache License 2.0 text
# $n/README.md states the provenance; its text is in the release notes.
COPYFILE_DISABLE=1 tar --uid 0 --gid 0 --uname "" --gname "" -cf - $n | bzip2 -9 > $n.tar.bz2
```

The archive's own bytes depend on file times, so to verify it compare the
model files rather than the archive:

```sh
tar xjf sherpa-onnx-zipformer-thai-int8-2024-06-20.tar.bz2
(cd sherpa-onnx-zipformer-thai-int8-2024-06-20 && shasum -a 256 *.onnx tokens.txt)
# 21ebb9302e1c72b352a4d14a4ae2cf0364dc741d1007dded5110e720b6e17ef4  decoder-epoch-12-avg-5.onnx
# 9ceb14519103b854bafb41b952ac0aaedc037825c9d5aa991a8849f93d8cfc7d  encoder-epoch-12-avg-5.int8.onnx
# 6ee983924b39ed7d5a57a57963daeaaeafcfc2095f0eae5bb0446fbba34842cf  joiner-epoch-12-avg-5.int8.onnx
# dd5fc99e7251a7dff28d459d812607c6dd4a3acfd248bdd8d869a5c251fc44f5  tokens.txt
```

These are the same as the files of the same names in the upstream archive.
The app checks the asset's SHA-256 while it downloads and installs nothing
that does not match.
