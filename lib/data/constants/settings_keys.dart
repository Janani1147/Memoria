/// Keys into the `settings` key/value table. Centralized so
/// [SettingsRepositoryImpl] (writer) and any other reader (e.g.
/// [SearchRepositoryImpl], which needs the live similarity threshold) never
/// drift apart on the string literal.
class SettingsKeys {
  SettingsKeys._();

  static const String themeMode = 'theme_mode';
  static const String backgroundIndexingEnabled = 'background_indexing_enabled';
  static const String indexOnWifiOnly = 'index_on_wifi_only';
  static const String minSimilarityPercent = 'min_similarity_percent';
}
