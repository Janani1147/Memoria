/// SQLite table and column names, kept as constants so the schema is
/// defined in exactly one place ([AppDatabase]) but referenced safely
/// everywhere else.
class DbConstants {
  DbConstants._();

  // --- documents ---------------------------------------------------------
  static const String tableDocuments = 'documents';
  static const String colId = 'id';
  static const String colTitle = 'title';
  static const String colPath = 'path';
  static const String colType = 'type';
  static const String colCreatedDate = 'created_date';
  static const String colModifiedDate = 'modified_date';
  static const String colOcrText = 'ocr_text';
  static const String colHash = 'hash';
  static const String colSizeBytes = 'size_bytes';
  static const String colIndexedAt = 'indexed_at';

  // --- embeddings ----------------------------------------------------------
  static const String tableEmbeddings = 'embeddings';
  static const String colEmbeddingId = 'id';
  static const String colDocumentId = 'document_id';
  static const String colVector = 'vector';
  static const String colDimension = 'dimension';
  static const String colChunkIndex = 'chunk_index';
  static const String colChunkText = 'chunk_text';

  // --- metadata (free-form key/value per document, e.g. EXIF, page count) --
  static const String tableMetadata = 'metadata';
  static const String colMetaId = 'id';
  static const String colMetaDocumentId = 'document_id';
  static const String colMetaKey = 'meta_key';
  static const String colMetaValue = 'meta_value';

  // --- recent_searches -------------------------------------------------------
  static const String tableRecentSearches = 'recent_searches';
  static const String colSearchId = 'id';
  static const String colQuery = 'query';
  static const String colSearchedAt = 'searched_at';
  static const String colResultCount = 'result_count';

  // --- index_status ----------------------------------------------------------
  static const String tableIndexStatus = 'index_status';
  static const String colStatusPath = 'path';
  static const String colStatusHash = 'hash';
  static const String colStatusLastChecked = 'last_checked';
  static const String colStatusState = 'state';

  // --- settings ------------------------------------------------------------
  static const String tableSettings = 'settings';
  static const String colSettingKey = 'key';
  static const String colSettingValue = 'value';
}
