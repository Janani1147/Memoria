enum AppThemeMode { system, light, dark }

class AppSettingsEntity {
  const AppSettingsEntity({
    this.themeMode = AppThemeMode.system,
    this.backgroundIndexingEnabled = true,
    this.indexOnWifiOnly = false,
    this.minSimilarityPercent = 15,
  });

  final AppThemeMode themeMode;
  final bool backgroundIndexingEnabled;

  /// Retained for UI parity with typical "sync" settings; Memoria is fully
  /// offline so this only affects nothing over network — it instead gates
  /// whether periodic indexing is allowed to run at all while charging vs.
  /// always, letting users limit battery impact.
  final bool indexOnWifiOnly;
  final int minSimilarityPercent;

  AppSettingsEntity copyWith({
    AppThemeMode? themeMode,
    bool? backgroundIndexingEnabled,
    bool? indexOnWifiOnly,
    int? minSimilarityPercent,
  }) {
    return AppSettingsEntity(
      themeMode: themeMode ?? this.themeMode,
      backgroundIndexingEnabled: backgroundIndexingEnabled ?? this.backgroundIndexingEnabled,
      indexOnWifiOnly: indexOnWifiOnly ?? this.indexOnWifiOnly,
      minSimilarityPercent: minSimilarityPercent ?? this.minSimilarityPercent,
    );
  }
}
