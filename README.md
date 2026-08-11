# Memoria

**Offline-First Personal Context Search Engine for Mobile Devices.**

Memoria lets you search your own PDFs, photos, screenshots, and notes using
natural language — "hostel fee receipt", "internship documents", "exam
timetable" — instead of exact filenames or keywords. Every step of the
pipeline (OCR, text cleaning, semantic embedding, vector search) runs
**entirely on-device**. There is no backend, no cloud API, no analytics, and
no network permission in release builds.

```
Import → OCR / PDF extraction → Text cleaning → Semantic embedding
       → Local vector storage (SQLite) → Cosine similarity search → Ranked results
```

## Features

- Import PDFs, images, screenshots, or an entire folder recursively
- Create plain-text notes
- OCR via Google ML Kit (on-device text recognition)
- PDF text extraction, with automatic OCR fallback for scanned PDFs
- Natural-language semantic search via Google MediaPipe Tasks Text Embedder
- Recent searches, search suggestions, and type filters
- Background + incremental indexing via WorkManager (detects new/changed/deleted files)
- Statistics screen (documents by type, storage used, search count)
- Material 3 UI with an original light/dark design system, Home screen categories and search

## Tech stack

Flutter · Dart · Android (minSdk 26) · Material 3 · Riverpod (state + DI) ·
Clean Architecture / MVVM · Repository pattern · SQLite (`sqflite`) ·
WorkManager · Google ML Kit Text Recognition · Google MediaPipe Tasks Text
Embedder (native Kotlin platform channel) · Cosine similarity.

## Before you build

Semantic search needs one binary model file that can't be checked into
source control — see **[`assets/models/README.md`](assets/models/README.md)**
for the one-time download step. The app builds and runs without it; search
just shows a clear "model not installed" error until it's added.

## Getting started

```bash
flutter pub get
flutter build apk
```

See **[INSTALLATION.md](INSTALLATION.md)** for the full setup guide
(Android SDK requirements, the model download step, and how to run on a
device/emulator), **[ARCHITECTURE.md](ARCHITECTURE.md)** for how the codebase
is organized, and **[DATABASE_SCHEMA.md](DATABASE_SCHEMA.md)** for the SQLite
schema.

## Privacy

Memoria never sends your documents, their text, or your search queries
anywhere. No Firebase, no analytics SDK, no crash reporter phoning home, no
`INTERNET` permission in release builds (`INTERNET` is only present in
debug/profile manifests, for Flutter's own dev tooling).

## Tests

```bash
flutter test
```

Covers core utilities (cosine similarity, text cleaning, hashing, vector
codec), the search repository (mocked datasources), and key presentational
widgets (empty/error states, match score badge, document type icon).
