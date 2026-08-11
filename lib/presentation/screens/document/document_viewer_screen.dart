import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/navigation/app_router.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/core/di/providers.dart';
import 'package:memoria/core/utils/date_formatter.dart';
import 'package:memoria/domain/entities/document_entity.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/widgets/common/app_toast.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';
import 'package:memoria/presentation/widgets/common/empty_state_view.dart';
import 'package:memoria/presentation/widgets/common/error_state_view.dart';
import 'package:memoria/presentation/widgets/document_thumbnail.dart';
import 'package:open_filex/open_filex.dart';

class DocumentViewerScreen extends ConsumerWidget {
  const DocumentViewerScreen({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentAsync = ref.watch(documentByIdProvider(documentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Document')),
      body: documentAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorStateView(
          failure: error is Failure ? error : const UnknownFailure(),
          onRetry: () => ref.invalidate(documentByIdProvider(documentId)),
        ),
        data: (document) {
          if (document == null) {
            return const EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'Document not found',
              message: 'This document may have been deleted.',
            );
          }
          return _DocumentContent(document: document);
        },
      ),
    );
  }
}

class _DocumentContent extends ConsumerWidget {
  const _DocumentContent({required this.document});

  final DocumentEntity document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final style = documentTypeStyle(document.type);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Center(child: DocumentThumbnail(document: document, size: 140)),
        const SizedBox(height: AppSpacing.lg),
        Text(document.title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: Chip(
            avatar: Icon(style.icon, size: 16),
            label: Text(style.label),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _MetaRow(label: 'Created', value: DateFormatter.full(document.createdDate)),
        _MetaRow(label: 'Modified', value: DateFormatter.full(document.modifiedDate)),
        _MetaRow(label: 'Indexed', value: DateFormatter.full(document.indexedAt)),
        _MetaRow(label: 'Size', value: _formatBytes(document.sizeBytes)),
        _MetaRow(label: 'Location', value: document.path),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () async {
                  if (document.type == DocumentType.note) {
                    context.push('${AppRoutes.noteEditor}?id=${document.id}');
                  } else {
                    final result = await OpenFilex.open(document.path);
                    if (context.mounted && result.type != ResultType.done) {
                      AppToast.show(context, result.message, type: AppToastType.error);
                    }
                  }
                },
                icon: Icon(document.type == DocumentType.note ? Icons.edit_rounded : Icons.open_in_new_rounded),
                label: Text(document.type == DocumentType.note ? 'Edit note' : 'Open file'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
                foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
              ),
              onPressed: () => _confirmDelete(context, ref),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Extracted text', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Text(
            document.ocrText.isEmpty ? 'No text was found in this document.' : document.ocrText,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete document?'),
        content: Text('"${document.title}" will be removed from Memoria\'s index. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref.read(deleteDocumentUseCaseProvider)(document.id);
    if (!context.mounted) return;
    result.fold(
      (_) {
        invalidateDocumentProvidersFromWidget(ref);
        context.pop();
      },
      (failure) => AppToast.show(context, failure.message, type: AppToastType.error),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 84, child: Text(label, style: theme.textTheme.labelMedium)),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
