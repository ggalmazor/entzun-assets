# Zipformer Thai (GigaSpeech2), int8, for Entzun

A repackaging, with nothing changed, of four files from the sherpa-onnx model
archive

    https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-zipformer-thai-2024-06-20.tar.bz2
    SHA-256 48819951fc31dde9339d44b7a91c60be8e74f928f9959066a0a0827f400049da (695 605 000 bytes)

namely encoder-epoch-12-avg-5.int8.onnx, decoder-epoch-12-avg-5.onnx,
joiner-epoch-12-avg-5.int8.onnx and tokens.txt, byte for byte. The upstream
archive also carries the fp32 encoder and joiner (about 600 MB) that Entzun
does not use, so the app downloads this smaller archive instead.

The model is the icefall Zipformer transducer trained on GigaSpeech2 Thai by
Yifan Yang (k2-fsa), https://huggingface.co/yfyeung/icefall-asr-gigaspeech2-th-zipformer-2024-06-20,
exported to ONNX by the sherpa-onnx project. It is licensed under the Apache
License 2.0; the licence text is in LICENSE.
