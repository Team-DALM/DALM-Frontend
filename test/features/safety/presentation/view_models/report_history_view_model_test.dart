import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_status_badge.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_safety_server.dart';

void main() {
  (ProviderContainer, FakeSafetyServer) setUpWith(
    FakeReply Function(RequestOptions request) reply,
  ) {
    final server = FakeSafetyServer(reply);
    final container = ProviderContainer.test(
      overrides: [dioProvider.overrideWithValue(server.dio)],
    );
    return (container, server);
  }

  group('신고 목록', () {
    List<String> ids(ProviderContainer container) => [
      for (final report in container.read(reportHistoryProvider).requireValue)
        report.id,
    ];

    test('다음 페이지까지 이어서 모두 불러온다', () async {
      final (container, server) = setUpWith(
        (request) => request.queryParameters['cursor'] == null
            ? page([reportJson('report-1')], next: 'next-1')
            : page([reportJson('report-2', status: 'RESOLVED')]),
      );
      container.listen(reportHistoryProvider, (_, _) {});
      expect(container.read(reportHistoryProvider).isLoading, isTrue);

      await container.read(reportHistoryProvider.future);

      expect(ids(container), ['report-1', 'report-2']);
      expect(server.log, ['GET reports', 'GET reports']);
    });

    test('다음 페이지가 있다는데 위치가 없으면 오류로 끝낸다', () async {
      final (container, _) = setUpWith(
        (_) =>
            ok({'items': <Object?>[], 'has_next': true, 'next_cursor': null}),
      );
      container.listen(reportHistoryProvider, (_, _) {});
      await expectLater(
        container.read(reportHistoryProvider.future),
        throwsFormatException,
      );
    });

    test('불러오지 못하면 오류로 두고, 새로고침하면 다시 채운다', () async {
      var fail = true;
      final (container, _) = setUpWith(
        (_) => fail ? failure(503, '점검 중') : page([reportJson('report-1')]),
      );
      container.listen(reportHistoryProvider, (_, _) {});
      await expectLater(
        container.read(reportHistoryProvider.future),
        throwsA(isA<NetworkException>()),
      );

      fail = false;
      await container.read(reportHistoryProvider.notifier).refresh();
      expect(ids(container), ['report-1']);

      fail = true;
      await expectLater(
        container.read(reportHistoryProvider.notifier).refresh(),
        throwsA(isA<NetworkException>()),
      );
      expect(ids(container), ['report-1']);
    });
  });

  group('신고 상세', () {
    test('한 건을 불러온다', () async {
      final (container, server) = setUpWith(
        (_) => ok(reportJson('3fa85f64-5717', detail: '얼굴이 보여요')),
      );
      final provider = reportDetailProvider('3fa85f64-5717');
      container.listen(provider, (_, _) {});
      final report = await container.read(provider.future);
      expect(server.log, ['GET reports/3fa85f64-5717']);
      expect(report.shortId, '3FA85F64');
      expect(report.detail, '얼굴이 보여요');
    });

    test('없는 신고면 오류 문구를 보여 줄 수 있다', () async {
      final (container, _) = setUpWith((_) => failure(404, '없음'));
      final provider = reportDetailProvider('report-1');
      container.listen(provider, (_, _) {});
      await expectLater(
        container.read(provider.future),
        throwsA(
          isA<NetworkException>().having(
            ReportHistoryViewModel.messageFor,
            '문구',
            '신고 내역을 찾을 수 없습니다.',
          ),
        ),
      );
    });
  });

  test('서버가 보내는 상태를 화면 상태로 바꾼다', () {
    ReportHistoryStatus status(String value) => ReportRecord(
      id: 'report-1',
      targetType: 'PHOTO',
      targetId: 'photo-1',
      reasonCode: 'OTHER',
      status: value,
      createdAt: DateTime(2026),
    ).historyStatus;

    expect(status('PENDING'), ReportHistoryStatus.reviewing);
    expect(status('REVIEWING'), ReportHistoryStatus.reviewing);
    expect(status('RESOLVED'), ReportHistoryStatus.resolved);
    expect(status('REJECTED'), ReportHistoryStatus.noViolation);
  });

  test('서버 문구가 아닌 오류는 안내 문구로 바꾼다', () {
    expect(
      ReportHistoryViewModel.messageFor(const FormatException('내부 오류')),
      '신고 내역을 처리하는 중 오류가 발생했습니다.',
    );
  });
}
