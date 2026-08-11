import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';

Future<DocumentType?> showSearchFiltersSheet(BuildContext context, DocumentType? current) {
  return showModalBottomSheet<DocumentType?>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter by type', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: current == null,
                    onSelected: (_) => Navigator.of(context).pop(null),
                  ),
                  for (final type in DocumentType.values)
                    ChoiceChip(
                      avatar: Icon(documentTypeStyle(type).icon, size: 18),
                      label: Text(documentTypeStyle(type).label),
                      selected: current == type,
                      onSelected: (_) => Navigator.of(context).pop(type),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
