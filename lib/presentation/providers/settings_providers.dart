import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/domain/entities/app_settings_entity.dart';

class SettingsNotifier extends StateNotifier<AppSettingsEntity> {
  SettingsNotifier(this._ref) : super(const AppSettingsEntity()) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    final result = await _ref.read(getSettingsUseCaseProvider)();
    result.fold((settings) => state = settings, (_) => null);
  }

  Future<void> update(AppSettingsEntity Function(AppSettingsEntity current) updater) async {
    final next = updater(state);
    state = next;
    await _ref.read(updateSettingsUseCaseProvider)(next);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettingsEntity>((ref) {
  return SettingsNotifier(ref);
});
