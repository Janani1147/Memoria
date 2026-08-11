import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/error/failures.dart';
import 'package:memoria/core/theme/app_theme.dart';
import 'package:memoria/presentation/widgets/common/error_state_view.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: AppTheme.light, home: Scaffold(body: child));
}

void main() {
  testWidgets('shows a specific title per failure type', (tester) async {
    await tester.pumpWidget(_wrap(const ErrorStateView(failure: PermissionFailure())));
    expect(find.text('Permission needed'), findsOneWidget);

    await tester.pumpWidget(_wrap(const ErrorStateView(failure: CorruptedPdfFailure())));
    expect(find.text('PDF looks corrupted'), findsOneWidget);
  });

  testWidgets('shows the retry button only when onRetry is provided', (tester) async {
    var retried = false;
    await tester.pumpWidget(_wrap(ErrorStateView(
      failure: const StorageFullFailure(),
      onRetry: () => retried = true,
    )));

    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('omits the retry button when onRetry is null', (tester) async {
    await tester.pumpWidget(_wrap(const ErrorStateView(failure: DatabaseFailure())));
    expect(find.text('Try again'), findsNothing);
  });
}
