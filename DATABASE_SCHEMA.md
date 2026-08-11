# Database schema

SQLite, via `sqflite`. Single file, `memoria.db`, in the app's documents
directory. Opened and created by
[`lib/data/datasources/local/app_database.dart`](lib/data/datasources/local/app_database.dart)
— that file is the single source of truth for the schema; this document is
a human-readable mirror of it.

```mermaid
erDiagram
    documents ||--o{ embeddings : "has chunks"
    documents ||--o{ metadata : "has"
    documents {
        TEXT id PK
        TEXT title
        TEXT path UK
        TEXT type
        INTEGER created_date
        INTEGER modified_date
        TEXT ocr_text
        TEXT hash
        INTEGER size_bytes
        INTEGER indexed_at
    }
    embeddings {
        TEXT id PK
        TEXT document_id FK
        BLOB vector
        INTEGER dimension
        INTEGER chunk_index
        TEXT chunk_text
    }
    metadata {
        INTEGER id PK
        TEXT document_id FK
        TEXT meta_key
        TEXT meta_value
    }
    recent_searches {
        INTEGER id PK
        TEXT query
        INTEGER searched_at
        INTEGER result_count
    }
    index_status {
        TEXT path PK
        TEXT hash
        INTEGER last_checked
        TEXT state
    }
    settings {
        TEXT key PK
        TEXT value
    }
```

## Tables

### `documents`
One row per imported/indexed file (or note).

| Column | Type | Notes |
|---|---|---|
| `id` | TEXT PK | SHA-256 of the file's absolute path — stable across re-indexes, deterministic (no UUID dependency needed). |
| `title` | TEXT | Filename without extension, or the note's title. |
| `path` | TEXT UNIQUE | Absolute filesystem path. For notes, a `.txt` file Memoria itself writes under the app's documents directory. |
| `type` | TEXT | One of `pdf`, `image`, `screenshot`, `note` (`DocumentType.storageValue`). |
| `created_date` | INTEGER | Epoch millis. Preserved across re-indexes (not overwritten on update). |
| `modified_date` | INTEGER | Epoch millis, from the file's `stat().modified` — the cheap signal incremental indexing checks first. |
| `ocr_text` | TEXT | Cleaned extracted text: OCR output, PDF text-layer/OCR output, or the note body. What's shown in the Document viewer and used for snippets. |
| `hash` | TEXT | SHA-256 of file bytes. Recomputed only when `modified_date` looks stale. |
| `size_bytes` | INTEGER | File size, for the Statistics screen. |
| `indexed_at` | INTEGER | Epoch millis of the last successful (re)index — drives "Recently indexed". |

Indexes: `idx_documents_type`, `idx_documents_indexed_at`.

### `embeddings`
One row per text chunk per document (long documents are split by
`TextCleaner.chunk`; short ones get exactly one row).

| Column | Type | Notes |
|---|---|---|
| `id` | TEXT PK | `"<document_id>-chunk-<index>"`. |
| `document_id` | TEXT FK → `documents.id` | `ON DELETE CASCADE`. |
| `vector` | BLOB | The embedding, packed as raw `float32` bytes (`VectorCodec`) — 4 bytes/dimension, not JSON. |
| `dimension` | INTEGER | Vector length, reported by the native MediaPipe embedder at init time. |
| `chunk_index` | INTEGER | Position within the document. |
| `chunk_text` | TEXT | The cleaned text this vector represents — surfaced as the search result snippet. |

Index: `idx_embeddings_document_id`.

### `metadata`
Free-form key/value extension point per document (e.g. future EXIF/page-count
data) so the schema doesn't need a migration for every new attribute.
`UNIQUE(document_id, meta_key)`, `ON DELETE CASCADE`.

### `recent_searches`
Search history for the Home screen's "Recent searches" chips and the
suggestions dropdown. Capped at `AppConstants.maxRecentSearches` (20) —
`SearchLocalDataSource.insertSearch` prunes older rows on every insert.

### `index_status`
Tracks the last-seen hash of every path Memoria has ever indexed,
independent of `documents` (so a deleted document's history briefly exists
here too, until incremental indexing catches up). This is what makes
"detect new / modified / deleted files" cheap without re-reading content.

### `settings`
Generic key/value store. Two producers write into it:
`SettingsRepositoryImpl` (theme mode, background-indexing toggle,
charging-only toggle, minimum match relevance — see
`lib/data/constants/settings_keys.dart`), and
`DocumentRepositoryImpl` (`watched_folders`, a JSON array of every folder
path the user has ever run "Import a folder" on, so background incremental
indexing knows what to rescan for new files).

## Why SQLite BLOB vectors instead of a vector database

The corpus this app targets — one person's documents — is small enough
(hundreds to low thousands of files) that a linear cosine-similarity scan
over all stored chunks completes in milliseconds. Storing vectors as packed
`float32` BLOBs keeps a 512-dimension embedding at ~2KB (vs. ~6-8KB as JSON
text) with zero parse overhead per search, without pulling in a dedicated
vector-database dependency for a workload that doesn't need one.
