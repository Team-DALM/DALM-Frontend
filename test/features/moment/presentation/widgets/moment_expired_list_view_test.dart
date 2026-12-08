import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/repositories/moment_repository.dart';
import 'package:dalm/features/moment/presentation/pages/moment_page.dart' as ui;
import 'package:dalm/features/moment/presentation/widgets/moment_expired_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('지나간 순간 탭에서 만료 목록을 조회하고 사진 ID로 이동한다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _Repository();
    String? tappedPhotoId;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [momentRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: ui.MomentPage(
            onSearchingMomentTap: (_) {},
            onMatchedMomentTap: (_) {},
            onExpiredMomentTap: (id) => tappedPhotoId = id,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('지나간 순간 1'));
    await tester.pumpAndSettle();
    expect(repository.statuses, contains(MomentStatus.expired));
    expect(find.text('저녁 하늘을 올려다본 순간'), findsOneWidget);
    expect(find.text('AUG 01 · 7 DAYS'), findsOneWidget);
    expect(find.text('7일 탐색이 종료됐어요.'), findsOneWidget);
    expect(find.text('연결되지 않은 사진도 당신의 하루로 계속 남아 있어요.'), findsOneWidget);
    await tester.tap(find.text('장면 다시 보기'));
    expect(tappedPhotoId, 'expired-photo-1');
    expect(tester.takeException(), isNull);
  });

  testWidgets('빈 목록에서도 당겨서 새로고침할 수 있다', (tester) async {
    final repository = _Repository()..empty = true;
    await _pumpList(tester, repository);
    expect(find.text('지나간 순간이 없어요.'), findsOneWidget);
    repository.empty = false;
    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(repository.statuses.length, 2);
    expect(find.text('저녁 하늘을 올려다본 순간'), findsOneWidget);
  });

  testWidgets('조회 실패 후 다시 시도하면 목록이 표시된다', (tester) async {
    final repository = _Repository()..fail = true;
    await _pumpList(tester, repository);
    final error = find.text('지나간 순간을 불러오지 못했어요.');
    for (var retry = 0; retry < 10 && error.evaluate().isEmpty; retry++) {
      await tester.pump(const Duration(seconds: 8));
    }
    expect(error, findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('저녁 하늘을 올려다본 순간'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpList(WidgetTester tester, _Repository repository) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [momentRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        home: Scaffold(body: MomentExpiredListView(onMomentTap: (_) {})),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _Repository implements MomentRepository {
  final statuses = <MomentStatus>[];
  bool empty = false;
  bool fail = false;

  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? cursor,
    int size = 20,
  }) async {
    statuses.add(status);
    if (fail) {
      throw Exception('조회 실패');
    }
    if (empty || status != MomentStatus.expired) {
      return const MomentPage(items: [], hasNext: false);
    }
    return MomentPage(
      hasNext: false,
      items: [
        MomentSummary(
          photoId: 'expired-photo-1',
          imageUrl: 'https://example.com/expired.jpg',
          aiTitle: '저녁 하늘을 올려다본 순간',
          status: MomentStatus.expired,
          registeredAt: DateTime(2026, 8, 1),
        ),
      ],
    );
  }
}
