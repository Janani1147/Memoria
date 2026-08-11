# Architecture

Memoria follows **Clean Architecture** with an **MVVM-flavored presentation
layer**, wired together with **Riverpod** as both the state-management
solution and the dependency-injection mechanism (no separate service
locator — `lib/core/di/providers.dart` is the composition root).

```
lib/
  core/          shared, framework-light building blocks
  domain/        entities + repository interfaces + use cases (pure Dart, no Flutter/plugin imports)
  data/          datasources, models, services, repository implementations (talks to plugins/DB/native code)
  presentation/  Riverpod providers (ViewModels) + screens + widgets (Flutter)
  workmanager/   background-isolate entry point for periodic/incremental indexing
```

Dependency direction is strictly inward:

```
presentation ──depends on──▶ domain ◀──depends on── data
```

`domain/` never imports anything from `data/` or `presentation/`. `data/`
implements the interfaces `domain/` declares. `presentation/` only talks to
`domain/` (entities + use cases), never directly to a datasource or SQL.

## Layers

### `domain/`
- **entities**: plain Dart classes (`DocumentEntity`, `EmbeddingEntity`,
  `SearchResultEntity`, `RecentSearchEntity`, `IndexStatusEntity`,
  `AppSettingsEntity`, `StatisticsEntity`). No persistence annotations, no
  Flutter imports.
- **repositories**: abstract interfaces (`DocumentRepository`,
  `SearchRepository`, `SettingsRepository`, `StatisticsRepository`).
- **usecases**: one class per user-facing action (`ImportDocumentUseCase`,
  `SearchDocumentsUseCase`, `ReindexAllUseCase`, ...), each a thin,
  testable wrapper around a single repository call. This is the "MVVM"
  seam — a ViewModel/provider calls a use case, never a repository
  directly, keeping business rules out of widgets.

### `data/`
- **datasources/local**: one class per SQLite table
  (`DocumentLocalDataSource`, `EmbeddingLocalDataSource`,
  `SearchLocalDataSource`, `SettingsLocalDataSource`,
  `IndexStatusLocalDataSource`), all sharing a single `AppDatabase`
  connection.
- **models**: `DocumentModel` / `EmbeddingModel` / `RecentSearchModel` — the
  `Map<String, Object?>` ⇄ entity mapping layer, so SQL column names never
  leak into `domain/`.
- **services**: the actual pipeline steps —
  `OcrService` (ML Kit), `PdfService` (Syncfusion text extraction +
  `pdfx` page rendering for scanned-PDF OCR), `EmbeddingService` (MediaPipe
  platform channel wrapper), `IndexingService` (orchestrates
  extract → clean → chunk → embed for one file), `ThumbnailService`.
- **repositories**: `DocumentRepositoryImpl`, `SearchRepositoryImpl`,
  `SettingsRepositoryImpl`, `StatisticsRepositoryImpl` — implement the
  `domain/repositories` interfaces, translate `MemoriaException`s into
  `Failure`s, and are the only place SQL/plugin calls happen.

### `presentation/`
- **providers**: `StateNotifier`/`FutureProvider` per feature
  (`ImportNotifier`, `SearchNotifier`, `RecentSearchesNotifier`,
  `SettingsNotifier`, plus read-only `FutureProvider`s for
  recently-indexed/statistics/index-status). These are the "ViewModels".
- **screens**: Home, Search results, Document viewer, Import, Settings,
  Statistics, Note editor — each a thin `ConsumerWidget`/`ConsumerStatefulWidget`
  that only reads provider state and calls notifier methods.
- **widgets/common**: the shared design-system primitives (`AppCard`,
  `EmptyStateView`, `ErrorStateView`, `MatchScoreBadge`, `ShimmerBox`,
  `AnimatedCounter`, `SuccessCheck`, `AppToast`, `AppPressScale`) every
  screen is built from.

### `core/`
- **theme**: `AppColors`, `AppSpacing`/`AppRadius`/`AppMotion`,
  `AppTextStyles`, `AppTheme` (light/dark `ThemeData`), and
  `AppSemanticColors` (a `ThemeExtension` for the accent/success/warning/
  border colors that don't map onto Material 3's `ColorScheme` slots).
- **error**: `MemoriaException` (thrown by `data/`) and `Failure` (returned
  to `presentation/`), plus the 1:1 mapping between them.
- **utils**: `Result<T>` (a small Either-style success/failure wrapper used
  at every repository boundary instead of throwing across layers),
  `CosineSimilarity`, `TextCleaner`, `HashUtil`, `VectorCodec`,
  `DateFormatter`.
- **di/providers.dart**: the composition root — every datasource, service,
  repository, and use case is wired here as a Riverpod `Provider`.
- **navigation**: `go_router` route table.

## The search pipeline, end to end

1. **Import** (`ImportScreen` → `ImportNotifier` → `ImportDocumentUseCase`
   / `ImportFolderUseCase` → `DocumentRepositoryImpl.importFile`/`importFolder`).
2. **Extract**: `IndexingService` picks the right extractor by
   `DocumentType` — `PdfService` for PDFs (native text layer, or
   page-by-page OCR via `pdfx` + `OcrService` if the PDF is scanned),
   `OcrService` for images/screenshots, raw file read for notes.
3. **Clean**: `TextCleaner.clean` (OCR/PDF text — strips scanner noise but
   keeps meaningful punctuation) or `TextCleaner.forNote` (notes — light
   touch only, since it's user-authored text that gets redisplayed
   verbatim, not noise-reduced).
4. **Chunk + embed**: `TextCleaner.chunk` splits long text into
   `AppConstants.maxEmbeddingInputChars`-sized pieces on sentence
   boundaries; each chunk goes through `EmbeddingService.embed`, which
   calls the native `TextEmbedderChannel` (MediaPipe Tasks) over a
   `MethodChannel`.
5. **Store**: `DocumentModel`/`EmbeddingModel` are written to SQLite —
   vectors as compact `float32` BLOBs via `VectorCodec`, not JSON text.
6. **Search**: `SearchRepositoryImpl.search` embeds the query the same way,
   brute-force scores every stored chunk with `CosineSimilarity.compute`,
   keeps the best-scoring chunk per document, filters by the user's
   minimum-relevance setting, and returns ranked `SearchResultEntity`s.

Brute-force scanning (no ANN index) is a deliberate choice: this is a
*personal* document archive (hundreds to low thousands of files), which
comfortably fits an in-memory linear scan in milliseconds — adding an
approximate-nearest-neighbor index would be complexity with no payoff at
this scale.

## Background indexing

`lib/workmanager/background_indexing_task.dart` registers a periodic
WorkManager task (`AppConstants.periodicIndexingInterval`, default 6h).
Because WorkManager runs the callback in a **separate headless Flutter
isolate/engine**, it cannot reach the app's Riverpod `ProviderContainer` —
it builds its own minimal instance of the same `data/` classes
(`AppDatabase.instance`, the local datasources, `IndexingService`,
`DocumentRepositoryImpl`) and calls `runIncrementalIndex()`, which:

1. Re-checks every previously-indexed path: gone → remove from the index;
   `mtime` newer than what's stored → re-extract/re-embed; unchanged →
   skip entirely (the actual "incremental" part).
2. Re-scans every folder the user has ever imported from (`importFolder`
   remembers the folder path in the `settings` table) for files that
   weren't there before.

`IndexStatusLocalDataSource`/`AppDatabase`'s `index_status` table and each
document's stored SHA-256 `hash` are what make change detection possible
without re-reading file content unnecessarily (the `mtime` check is the
cheap first filter; the hash is recomputed only for files that actually
need re-indexing).

## Error handling

Every failure mode the spec calls out maps to one `MemoriaException` →
`Failure` pair, so the UI never has to guess what went wrong:
`PermissionDeniedException`, `OcrFailedException`, `EmbeddingFailedException`,
`ModelNotFoundException`, `CorruptedPdfException`, `StorageFullException`,
`FileMissingException`, plus `DatabaseException` and
`UnsupportedFileTypeException`. `ErrorStateView` renders a distinct
icon/title/message per type instead of a generic "Something went wrong".
