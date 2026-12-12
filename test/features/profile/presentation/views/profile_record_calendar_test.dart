import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_record_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('윤년의 29일과 중복 기록을 좁은 화면에 표시한다', (tester) async {
    final page = MomentPage(
      hasNext: false,
      items: [
        for (final day in [28, 29, 29, 30])
          MomentSummary(
            photoId: 'p$day',
            imageUrl: '',
            status: MomentStatus.matched,
            registeredAt: DateTime(2024, 2, day),
          ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentMonthMomentsProvider.overrideWith((ref) async => page),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 280,
              child: ProfileRecordCalendar(month: DateTime(2024, 2)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2월 중 2일 기록했어요'), findsOneWidget);
    expect(find.text('29'), findsOneWidget);
    expect(find.text('30'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
