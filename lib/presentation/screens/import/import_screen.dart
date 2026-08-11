import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/widgets/common/app_card.dart';
import 'package:memoria/presentation/widgets/common/error_state_view.dart';
import 'package:memoria/presentation/widgets/common/success_check.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

class ImportScreen extends ConsumerWidget {
  const ImportScreen({super.key});

  Future<bool> _ensureStoragePermission(BuildContext context) async {
    final status = await Permission.manageExternalStorage.status;
    if (status.isGranted) return true;

    final result = await Permission.manageExternalStorage.request();
    if (result.isGranted) return true;

    // Fall back to the legacy scoped-media permission for Android <11,
    // where MANAGE_EXTERNAL_STORAGE doesn't apply.
    final photos = await Permission.photos.request();
    return photos.isGranted;
  }

  Future<void> _importFiles(BuildContext context, WidgetRef ref) async {
    if (!await _ensureStoragePermission(context)) {
      if (context.mounted) {
        _showPermissionError(context);
      }
      return;
    }
    final picked = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'bmp'],
    );
    if (picked == null || picked.files.isEmpty) return;

    final notifier = ref.read(importNotifierProvider.notifier);
    for (final file in picked.files) {
      final path = file.path;
      if (path == null) continue;
      final ext = p.extension(path).toLowerCase();
      final type = ext == '.pdf'
          ? DocumentType.pdf
          : path.toLowerCase().contains('screenshot')
              ? DocumentType.screenshot
              : DocumentType.image;
      await notifier.importFile(path, type);
    }
  }

  Future<void> _importFolder(BuildContext context, WidgetRef ref) async {
    if (!await _ensureStoragePermission(context)) {
      if (context.mounted) {
        _showPermissionError(context);
      }
      return;
    }
    final folderPath = await FilePicker.platform.getDirectoryPath();
    if (folderPath == null) return;
    await ref.read(importNotifierProvider.notifier).importFolder(folderPath);
  }

  void _showPermissionError(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage permission needed'),
        content: const Text(
          'Memoria needs access to device storage to find and index your PDFs, photos, and screenshots. '
          'You can grant this in system Settings.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(importNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Import')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ImportActionCard(
              icon: Icons.description_outlined,
              title: 'Import files',
              subtitle: 'PDFs, photos, or screenshots',
              onTap: state.status == ImportStatus.running ? null : () => _importFiles(context, ref),
            ),
            const SizedBox(height: AppSpacing.md),
            _ImportActionCard(
              icon: Icons.folder_outlined,
              title: 'Import a folder',
              subtitle: 'Index every supported file inside, recursively',
              onTap: state.status == ImportStatus.running ? null : () => _importFolder(context, ref),
            ),
            const SizedBox(height: AppSpacing.md),
            _ImportActionCard(
              icon: Icons.note_add_outlined,
              title: 'New note',
              subtitle: 'Write a searchable text note',
              onTap: () => context.push(AppRoutes.noteEditor),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(child: _ImportStatusPanel(state: state)),
          ],
        ),
      ),
    );
  }
}

class _ImportActionCard extends StatelessWidget {
  const _ImportActionCard({required this.icon, required this.title, required this.subtitle, this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _ImportStatusPanel extends StatelessWidget {
  const _ImportStatusPanel({required this.state});

  final ImportState state;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case ImportStatus.idle:
        return const SizedBox.shrink();
      case ImportStatus.running:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.md),
              Text(
                state.currentFileName != null ? 'Indexing "${p.basename(state.currentFileName!)}"…' : 'Indexing…',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      case ImportStatus.success:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SuccessCheck(),
              const SizedBox(height: AppSpacing.md),
              Text(
                state.importedCount == 1
                    ? 'Imported and indexed 1 document'
                    : 'Imported and indexed ${state.importedCount} documents',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      case ImportStatus.error:
        // ImportNotifier always sets `failure` alongside the error status;
        // the fallback keeps this widget total without asserting on it.
        return ErrorStateView(
          failure: state.failure ?? const UnknownFailure('Import failed for an unknown reason.'),
        );
    }
  }
}
