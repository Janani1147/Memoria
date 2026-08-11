import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/theme/app_theme.dart';
import 'package:memoria/domain/entities/document_type.dart';
import 'package:memoria/presentation/widgets/common/document_type_icon.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: AppTheme.light, home: Scaffold(body: child));
}

void main() {
  testWidgets('renders a distinct icon per document type', (tester) async {
    for (final type in DocumentType.values) {
      await tester.pumpWidget(_wrap(DocumentTypeIcon(type: type)));
      expect(find.byIcon(documentTypeStyle(type).icon), findsOneWidget);
    }
  });

  test('documentTypeStyle returns a human label for every type', () {
    for (final type in DocumentType.values) {
      expect(documentTypeStyle(type).label, isNotEmpty);
    }
  });
}
