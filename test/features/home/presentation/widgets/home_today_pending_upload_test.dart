import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/presentation/states/home_today_pending_upload.dart';
import 'package:dalm/features/home/presentation/widgets/home_today_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String>> show(
    WidgetTester tester,
    HomeTodayPendingUpload pending,
  ) async {
    final taps = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: DalmTheme.light,
        home: Scaffold(
          body: HomeTodaySection(
            home: const HomeOverview(
              canRegister: true,
              todayPhoto: null,
              searchingMoments: [],
              recentMatch: null,
              unviewedMatchCount: 0,
            ),
            viewed: false,
            onUpload: () => taps.add('upload'),
            onRetry: () => taps.add('retry-home'),
            onMatch: taps.add,
            onDetail: taps.add,
            pendingUpload: pending,
            onPendingUploadTap: () => taps.add('pending'),
          ),
        ),
      ),
    );
    await tester.pump();
    return taps;
  }

  testWidgets('올리는 중인 사진은 서버 상태 대신 진행률과 함께 보여 주고, 누르면 진행 화면으로 간다', (
    tester,
  ) async {
    final taps = await show(
      tester,
      const HomeTodayPendingUpload(
        imagePath: '/missing.jpg',
        status: HomeTodayPendingUploadStatus.uploading,
        percent: 40,
      ),
    );

    expect(find.text('오늘의 장면을 올리고 있어요'), findsOneWidget);
    expect(find.text('올리는 중 40%'), findsOneWidget);
    expect(find.text('오늘 사진 올리기'), findsNothing);

    await tester.tap(find.text('오늘의 장면을 올리고 있어요'));
    expect(taps, ['pending']);
  });

  testWidgets('다시 보내는 중이면 그렇다고 알린다', (tester) async {
    await show(
      tester,
      const HomeTodayPendingUpload(
        imagePath: '/missing.jpg',
        status: HomeTodayPendingUploadStatus.retrying,
      ),
    );

    expect(find.text('연결이 불안정해 다시 보내는 중'), findsOneWidget);
  });

  testWidgets('보내지 못한 사진은 다시 시도 버튼을 보여 준다', (tester) async {
    final taps = await show(
      tester,
      const HomeTodayPendingUpload(
        imagePath: '/missing.jpg',
        status: HomeTodayPendingUploadStatus.failed,
      ),
    );

    expect(find.text('사진을 보내지 못했어요'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    expect(taps, ['pending']);
  });
}
