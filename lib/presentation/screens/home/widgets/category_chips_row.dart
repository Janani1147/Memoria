import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/providers/document_providers.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';

class CategoryChipsRow extends ConsumerWidget {
  const CategoryChipsRow({super.key, required this.onSelected});

  final ValueChanged<DocumentType?> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(documentCountsByTypeProvider).valueOrNull ?? const {};

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: DocumentType.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final type = DocumentType.values[index];
          final style = documentTypeStyle(type);
          final count = counts[type] ?? 0;
          return GestureDetector(
            onTap: () => onSelected(type),
            child: Container(
              width: 84,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DocumentTypeIcon(type: type, size: 36),
                  const SizedBox(height: AppSpacing.xs),
                  Text(style.label, style: Theme.of(context).textTheme.labelSmall),
                  Text('$count', style: Theme.of(context).textTheme.labelMedium),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
