import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/features/profile/presentation/views/profile_vision_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('앱으로 돌아와 다시 불러오지 못해도 보던 요약을 지우지 않는다', (tester) async {
    var fail = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentMonthMomentsProvider.overrideWith(
            (ref) async => const MomentPage(items: [], hasNext: false),
          ),
          currentMonthMomentSummaryProvider.overrideWith((ref) async {
            if (fail) throw Exception('연결 끊김');
            return _summary;
          }),
        ],
        child: const MaterialApp(home: ProfileVisionDetailScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('8월'), findsWidgets);
    final title = tester.widgetList<Text>(find.textContaining('8월')).length;

    fail = true;
    ProviderScope.containerOf(
      tester.element(find.byType(ProfileVisionDetailScreen)),
    ).invalidate(currentMonthMomentSummaryProvider);
    // 자동으로 다시 시도하는 동안에도, 다 실패한 뒤에도 그대로다.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 7));
      expect(find.textContaining('8월'), findsNWidgets(title));
    }
    expect(find.textContaining('다시 시도'), findsNothing);
  });

  testWidgets('처음부터 불러오지 못하면 다시 시도로 불러온다', (tester) async {
    var fail = true;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          currentMonthMomentsProvider.overrideWith(
            (ref) async => const MomentPage(items: [], hasNext: false),
          ),
          currentMonthMomentSummaryProvider.overrideWith((ref) async {
            if (fail) throw Exception('연결 끊김');
            return _summary;
          }),
        ],
        child: const MaterialApp(home: ProfileVisionDetailScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('8월'), findsNothing);

    fail = false;
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('8월'), findsWidgets);
  });
}

const _summary = MonthlyMomentSummary(
  month: '2026-08',
  photoCount: 23,
  analyzedPhotoCount: 10,
  registrationHours: {18: 4},
  featureCounts: {
    'scene': {'공간': 7},
  },
);
