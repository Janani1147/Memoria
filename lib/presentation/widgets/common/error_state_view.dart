import 'package:flutter/material.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/theme/app_spacing.dart';

/// Beautiful, specific error states: every [Failure] subtype gets its own
/// icon/copy instead of a generic "Something went wrong", per the spec's
/// explicit error-handling list (permission denied, OCR failure, embedding
/// failure, corrupted PDF, storage full, missing file).
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({super.key, required this.failure, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  IconData get _icon => switch (failure) {
        PermissionFailure() => Icons.lock_outline_rounded,
        OcrFailure() => Icons.text_fields_rounded,
        EmbeddingFailure() => Icons.psychology_alt_outlined,
        ModelNotFoundFailure() => Icons.model_training_outlined,
        CorruptedPdfFailure() => Icons.picture_as_pdf_outlined,
        StorageFullFailure() => Icons.sd_card_alert_outlined,
        FileMissingFailure() => Icons.find_in_page_outlined,
        DatabaseFailure() => Icons.storage_outlined,
        UnsupportedFileTypeFailure() => Icons.block_outlined,
        UnknownFailure() => Icons.error_outline_rounded,
      };

  String get _title => switch (failure) {
        PermissionFailure() => 'Permission needed',
        OcrFailure() => "Couldn't read this file",
        EmbeddingFailure() => 'Search index failed',
        ModelNotFoundFailure() => 'Search model not installed',
        CorruptedPdfFailure() => 'PDF looks corrupted',
        StorageFullFailure() => 'Storage is full',
        FileMissingFailure() => 'File not found',
        DatabaseFailure() => 'Something went wrong',
        UnsupportedFileTypeFailure() => 'Unsupported file',
        UnknownFailure() => 'Something went wrong',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 40, color: theme.colorScheme.error),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(_title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(failure.message, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
