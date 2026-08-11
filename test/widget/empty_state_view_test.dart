import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/theme/app_theme.dart';
import 'package:memoria/presentation/widgets/common/empty_state_view.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: AppTheme.light, home: Scaffold(body: child));
}

void main() {
  testWidgets('shows icon, title, and message', (tester) async {
    await tester.pumpWidget(_wrap(const EmptyStateView(
      icon: Icons.inbox_outlined,
      title: 'Nothing here yet',
      message: 'Import something to get started.',
    )));

    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('Import something to get started.'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('shows an action button only when both label and callback are provided', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_wrap(EmptyStateView(
      icon: Icons.add,
      title: 'Empty',
      message: 'Message',
      actionLabel: 'Import now',
      onAction: () => tapped = true,
    )));

    expect(find.widgetWithText(FilledButton, 'Import now'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Import now'));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
