# Text embedder model (required, one-time manual step)

Memoria's semantic search runs entirely on-device using **Google MediaPipe
Tasks Text Embedder**. MediaPipe's `.tflite` model weights are a multi-MB
binary artifact distributed by Google — they cannot be generated, so they
are **not** checked into this repository and must be downloaded once before
the first build.

## What to download

Google publishes two compatible text embedder models for MediaPipe Tasks:

| Model | Size | Notes |
|---|---|---|
| `universal_sentence_encoder.tflite` | ~100 MB | Best semantic quality, recommended |
| `average_word_embedder.tflite` | ~2 MB | Much smaller, lower quality, good for constrained devices |

Download either one from the official MediaPipe model index:

`https://storage.googleapis.com/mediapipe-models/text_embedder/<model_name>/float32/latest/<model_name>.tflite`

(the exact download links are also listed on the MediaPipe "Text Embedder"
task page under ai.google.dev/edge/mediapipe).

## Where to put it

Rename the downloaded file and place it at:

```
assets/models/text_embedder.tflite
```

That exact filename is what [`EmbeddingService`](../../lib/data/services/embedding_service.dart)
and the native channel (`MEMORIA_MODEL_ASSET_PATH` in
[`app_constants.dart`](../../lib/core/constants/app_constants.dart)) look for.

## Why this can't be automated

- The file is proprietary Google binary weight data, not source — it isn't
  something a code generator produces.
- It is too large to embed as a text-based patch.
- Google's license for the model requires it be obtained directly from
  their distribution channel.

## What happens if it's missing

The app builds and installs fine without it. The first time it tries to
embed text (indexing a document or running a search), `EmbeddingService`
surfaces a catchable `ModelNotFoundException`, which the UI shows as a
clear "Semantic search model not installed" error state — see
[`error/exceptions.dart`](../../lib/core/error/exceptions.dart) and the
Error Handling section of `ARCHITECTURE.md`. Nothing crashes.
