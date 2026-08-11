import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memoria/core/theme/app_theme.dart';
import 'package:memoria/presentation/widgets/common/match_score_badge.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: AppTheme.light, home: Scaffold(body: Center(child: child)));
}

void main() {
  testWidgets('renders the score as a rounded percentage', (tester) async {
    await tester.pumpWidget(_wrap(const MatchScoreBadge(score: 0.873)));

    expect(find.text('87% match'), findsOneWidget);
  });

  testWidgets('clamps scores above 1.0 to 100%', (tester) async {
    await tester.pumpWidget(_wrap(const MatchScoreBadge(score: 1.4)));

    expect(find.text('100% match'), findsOneWidget);
  });

  testWidgets('clamps negative scores to 0%', (tester) async {
    await tester.pumpWidget(_wrap(const MatchScoreBadge(score: -0.2)));

    expect(find.text('0% match'), findsOneWidget);
  });
}
