import 'package:dalm/features/moment/data/datasources/moment_remote_data_source.dart';
import 'package:dalm/features/moment/data/dtos/moment_page_dto.dart';
import 'package:dalm/features/moment/data/dtos/moment_summary_dto.dart';
import 'package:dalm/features/moment/data/dtos/monthly_moment_summary_dto.dart';
import 'package:dalm/features/moment/data/repositories/moment_repository_impl.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MomentRepositoryImpl', () {
    test('조회 조건을 DataSource에 전달하고 DTO를 Entity로 변환한다', () async {
      final dataSource = _FakeMomentRemoteDataSource(
        result: MomentPageDto(
          items: [_createSearchingDto()],
          hasNext: true,
          nextCursor: 'next-cursor',
          searchingCount: 23,
          matchedCount: 4,
        ),
      );
      final repository = MomentRepositoryImpl(dataSource);

      final result = await repository.getMoments(
        status: MomentStatus.searching,
        month: '2026-09',
        cursor: 'current-cursor',
        size: 10,
      );

      expect(dataSource.receivedStatus, 'SEARCHING');
      expect(dataSource.receivedCursor, 'current-cursor');
      expect(dataSource.receivedMonth, '2026-09');
      expect(dataSource.receivedSize, 10);
      expect(result.items, hasLength(1));
      expect(result.items.single.status, MomentStatus.searching);
      expect(result.nextCursor, 'next-cursor');
      expect(result.hasNext, isTrue);
      expect(result.totalCount, 23);
    });

    test('각 Domain 상태를 백엔드 상태 문자열로 변환한다', () async {
      const cases = {
        MomentStatus.searching: 'SEARCHING',
        MomentStatus.matched: 'MATCHED',
        MomentStatus.expired: 'EXPIRED',
        MomentStatus.hidden: 'HIDDEN',
      };

      for (final entry in cases.entries) {
        final dataSource = _FakeMomentRemoteDataSource(
          result: const MomentPageDto(items: [], hasNext: false),
        );
        final repository = MomentRepositoryImpl(dataSource);

        await repository.getMoments(status: entry.key);

        expect(dataSource.receivedStatus, entry.value);
      }
    });
  });
}

final class _FakeMomentRemoteDataSource implements MomentRemoteDataSource {
  _FakeMomentRemoteDataSource({required this.result});

  final MomentPageDto result;
  String? receivedStatus;
  String? receivedCursor;
  String? receivedMonth;
  int? receivedSize;

  @override
  Future<MomentPageDto> getMoments({
    required String status,
    String? cursor,
    int size = 20,
    String? month,
  }) async {
    receivedStatus = status;
    receivedMonth = month;
    receivedCursor = cursor;
    receivedSize = size;

    return result;
  }

  @override
  Future<MonthlyMomentSummaryDto> getMonthlySummary({String? month}) async {
    throw UnimplementedError();
  }
}

MomentSummaryDto _createSearchingDto() {
  return MomentSummaryDto(
    photoId: 'photo-1',
    imageUrl: 'https://example.com/photo.jpg',
    aiTitle: '비가 그친 골목의 빛',
    status: 'SEARCHING',
    registeredAt: DateTime.utc(2026, 9, 15, 10),
    searchExpiresAt: DateTime.utc(2026, 9, 22, 10),
    remainingDays: 4,
  );
}
