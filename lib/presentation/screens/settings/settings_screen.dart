import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/constants/app_constants.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/app_settings_entity.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/providers/settings_providers.dart';
import 'package:memoria/presentation/widgets/common/app_toast.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<AppThemeMode>(
            segments: const [
              ButtonSegment(value: AppThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
              ButtonSegment(value: AppThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selection) => notifier.update((s) => s.copyWith(themeMode: selection.first)),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Indexing', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Background indexing'),
            subtitle: const Text('Automatically detect new, changed, and deleted files every few hours'),
            value: settings.backgroundIndexingEnabled,
            onChanged: (value) => notifier.update((s) => s.copyWith(backgroundIndexingEnabled: value)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Only index while charging'),
            subtitle: const Text('Reduce battery impact of background indexing'),
            value: settings.indexOnWifiOnly,
            onChanged: (value) => notifier.update((s) => s.copyWith(indexOnWifiOnly: value)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Minimum match relevance: ${settings.minSimilarityPercent}%', style: Theme.of(context).textTheme.bodyMedium),
          Slider(
            value: settings.minSimilarityPercent.toDouble(),
            min: 0,
            max: 60,
            divisions: 12,
            label: '${settings.minSimilarityPercent}%',
            onChanged: (value) => notifier.update((s) => s.copyWith(minSimilarityPercent: value.round())),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.tonalIcon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              AppToast.show(context, 'Rebuilding search index…');
              final result = await ref.read(reindexAllUseCaseProvider)();
              invalidateDocumentProvidersFromWidget(ref);
              if (!context.mounted) return;
              messenger.hideCurrentSnackBar();
              result.fold(
                (_) => AppToast.show(context, 'Index rebuilt.', type: AppToastType.success),
                (failure) => AppToast.show(context, failure.message, type: AppToastType.error),
              );
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Rebuild index now'),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline_rounded),
            title: Text(AppConstants.appName),
            subtitle: Text('Offline-first personal context search engine. Version 1.0.0.'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.lock_outline_rounded),
            title: Text('100% offline'),
            subtitle: Text('No cloud APIs, no backend, no data ever leaves this device.'),
          ),
        ],
      ),
    );
  }
}
