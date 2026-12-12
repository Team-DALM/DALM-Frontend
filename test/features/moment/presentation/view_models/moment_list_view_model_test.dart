import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/domain/repositories/moment_repository.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MomentListViewModel', () {
    test('선택한 연월로 다음 페이지와 새로고침을 요청하고 전체 기간 복귀 시 초기화한다', () async {
      final repository = _FakeMomentRepository(
        responses: [
          _createPage(photoIds: ['first'], hasNext: true, nextCursor: 'more'),
          _createPage(photoIds: ['second']),
          _createPage(photoIds: ['refresh']),
          _createPage(photoIds: ['all']),
        ],
      );
      final container = _createContainer(repository);
      addTearDown(container.dispose);
      final provider = momentListViewModelProvider(MomentStatus.searching);
      container.read(momentMonthProvider.notifier).select('2026-09');
      await container.read(provider.future);
      await container.read(provider.notifier).loadMore();
      await container.read(provider.notifier).refresh();
      container.read(momentMonthProvider.notifier).select(null);
      final list = await container.read(provider.future);
      expect(list.items.single.photoId, 'all');
      expect(repository.months, ['2026-09', '2026-09', '2026-09', null]);
    });

    test('최초 조회 결과를 MomentListState로 저장한다', () async {
      final firstPage = _createPage(
        photoIds: const ['photo-1'],
        hasNext: true,
        nextCursor: 'cursor-1',
      );
      final repository = _FakeMomentRepository(responses: [firstPage]);
      final container = _createContainer(repository);
      addTearDown(container.dispose);

      final result = await container.read(
        momentListViewModelProvider(MomentStatus.searching).future,
      );

      expect(result.items.map((item) => item.photoId), ['photo-1']);
      expect(result.hasNext, isTrue);
      expect(result.nextCursor, 'cursor-1');
      expect(result.isLoadingMore, isFalse);
      expect(repository.calls, hasLength(1));
      expect(repository.calls.single.status, MomentStatus.searching);
      expect(repository.calls.single.cursor, isNull);
    });

    test('refresh를 호출하면 첫 페이지부터 다시 조회한다', () async {
      final repository = _FakeMomentRepository(
        responses: [
          _createPage(photoIds: const ['old-photo']),
          _createPage(photoIds: const ['new-photo']),
        ],
      );
      final container = _createContainer(repository);
      addTearDown(container.dispose);
      final provider = momentListViewModelProvider(MomentStatus.searching);

      await container.read(provider.future);
      await container.read(provider.notifier).refresh();

      final result = container.read(provider).requireValue;

      expect(result.items.map((item) => item.photoId), ['new-photo']);
      expect(repository.calls, hasLength(2));
      expect(repository.calls.last.cursor, isNull);
    });

    test('loadMore를 호출하면 다음 페이지를 기존 목록 뒤에 추가한다', () async {
      final repository = _FakeMomentRepository(
        responses: [
          _createPage(
            photoIds: const ['photo-1'],
            hasNext: true,
            nextCursor: 'cursor-1',
          ),
          _createPage(photoIds: const ['photo-2']),
        ],
      );
      final container = _createContainer(repository);
      addTearDown(container.dispose);
      final provider = momentListViewModelProvider(MomentStatus.searching);

      await container.read(provider.future);
      await container.read(provider.notifier).loadMore();

      final result = container.read(provider).requireValue;

      expect(result.items.map((item) => item.photoId), ['photo-1', 'photo-2']);
      expect(result.hasNext, isFalse);
      expect(result.nextCursor, isNull);
      expect(result.isLoadingMore, isFalse);
      expect(repository.calls, hasLength(2));
      expect(repository.calls.last.cursor, 'cursor-1');
    });

    test('다음 페이지가 없으면 loadMore가 추가 요청을 보내지 않는다', () async {
      final repository = _FakeMomentRepository(
        responses: [
          _createPage(photoIds: const ['photo-1']),
        ],
      );
      final container = _createContainer(repository);
      addTearDown(container.dispose);
      final provider = momentListViewModelProvider(MomentStatus.searching);

      await container.read(provider.future);
      await container.read(provider.notifier).loadMore();

      expect(repository.calls, hasLength(1));
    });

    test('다음 페이지 조회 실패 시 기존 목록을 유지하고 로딩을 종료한다', () async {
      final failure = StateError('다음 페이지 조회 실패');
      final repository = _FakeMomentRepository(
        responses: [
          _createPage(
            photoIds: const ['photo-1'],
            hasNext: true,
            nextCursor: 'cursor-1',
          ),
          failure,
        ],
      );
      final container = _createContainer(repository);
      addTearDown(container.dispose);
      final provider = momentListViewModelProvider(MomentStatus.searching);

      await container.read(provider.future);

      await expectLater(
        container.read(provider.notifier).loadMore(),
        throwsA(same(failure)),
      );

      final result = container.read(provider).requireValue;

      expect(result.items.map((item) => item.photoId), ['photo-1']);
      expect(result.isLoadingMore, isFalse);
      expect(result.hasNext, isTrue);
      expect(result.nextCursor, 'cursor-1');
    });
  });
}

ProviderContainer _createContainer(MomentRepository repository) {
  return ProviderContainer(
    overrides: [momentRepositoryProvider.overrideWithValue(repository)],
  );
}

MomentPage _createPage({
  required List<String> photoIds,
  bool hasNext = false,
  String? nextCursor,
}) {
  return MomentPage(
    items: photoIds.map(_createMoment).toList(),
    hasNext: hasNext,
    nextCursor: nextCursor,
  );
}

MomentSummary _createMoment(String photoId) {
  return MomentSummary(
    photoId: photoId,
    imageUrl: 'https://example.com/$photoId.jpg',
    aiTitle: '비가 그친 골목의 빛',
    status: MomentStatus.searching,
    registeredAt: DateTime.utc(2026, 9, 15, 10),
    searchExpiresAt: DateTime.utc(2026, 9, 22, 10),
    remainingDays: 4,
  );
}

final class _FakeMomentRepository implements MomentRepository {
  _FakeMomentRepository({required List<Object> responses})
    : _responses = List.of(responses);

  final List<Object> _responses;
  final months = <String?>[];
  final List<({MomentStatus status, String? cursor, int size})> calls = [];

  @override
  Future<MomentPage> getMoments({
    required MomentStatus status,
    String? month,
    String? cursor,
    int size = 20,
  }) async {
    months.add(month);
    calls.add((status: status, cursor: cursor, size: size));

    final response = _responses.removeAt(0);

    if (response is MomentPage) {
      return response;
    }

    throw response;
  }
}
