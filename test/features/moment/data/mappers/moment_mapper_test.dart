import 'package:dalm/features/moment/data/dtos/moment_page_dto.dart';
import 'package:dalm/features/moment/data/dtos/moment_summary_dto.dart';
import 'package:dalm/features/moment/data/mappers/moment_mapper.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MomentMapper', () {
    test('SEARCHING DTO를 탐색 중 MomentSummary로 변환한다', () {
      final dto = _createSummaryDto(status: 'searching');

      final result = MomentMapper.toSummaryEntity(dto);

      expect(result.photoId, dto.photoId);
      expect(result.imageUrl, dto.imageUrl);
      expect(result.aiTitle, dto.aiTitle);
      expect(result.status, MomentStatus.searching);
      expect(result.registeredAt, dto.registeredAt);
      expect(result.searchExpiresAt, dto.searchExpiresAt);
      expect(result.remainingDays, dto.remainingDays);
      expect(result.matchId, isNull);
      expect(result.matchedAt, isNull);
    });

    test('MATCHED DTO를 매칭 완료 MomentSummary로 변환한다', () {
      final matchedAt = DateTime.utc(2026, 9, 18, 12);
      final dto = _createSummaryDto(
        status: 'MATCHED',
        searchExpiresAt: null,
        remainingDays: null,
        matchId: 'match-1',
        matchedAt: matchedAt,
      );

      final result = MomentMapper.toSummaryEntity(dto);

      expect(result.status, MomentStatus.matched);
      expect(result.matchId, 'match-1');
      expect(result.matchedAt, matchedAt);
    });

    test('탐색 중 DTO에 탐색 진행 정보가 없으면 FormatException을 던진다', () {
      final dto = _createSummaryDto(
        status: 'SEARCHING',
        includeSearchInfo: false,
      );

      expect(
        () => MomentMapper.toSummaryEntity(dto),
        throwsA(isA<FormatException>()),
      );
    });

    test('매칭 완료 DTO에 매칭 정보가 없으면 FormatException을 던진다', () {
      final dto = _createSummaryDto(
        status: 'MATCHED',
        searchExpiresAt: null,
        remainingDays: null,
      );

      expect(
        () => MomentMapper.toSummaryEntity(dto),
        throwsA(isA<FormatException>()),
      );
    });

    test('지원하지 않는 상태이면 FormatException을 던진다', () {
      final dto = _createSummaryDto(status: 'UNKNOWN');

      expect(
        () => MomentMapper.toSummaryEntity(dto),
        throwsA(isA<FormatException>()),
      );
    });

    test('페이지 DTO를 수정할 수 없는 MomentPage로 변환한다', () {
      final dto = MomentPageDto(
        items: [_createSummaryDto()],
        hasNext: true,
        nextCursor: 'cursor-1',
      );

      final result = MomentMapper.toPageEntity(dto);

      expect(result.items, hasLength(1));
      expect(result.hasNext, isTrue);
      expect(result.nextCursor, 'cursor-1');
      expect(
        () => result.items.add(result.items.first),
        throwsA(isA<UnsupportedError>()),
      );
    });
  });
}

MomentSummaryDto _createSummaryDto({
  String status = 'SEARCHING',
  DateTime? searchExpiresAt,
  int? remainingDays,
  String? matchId,
  DateTime? matchedAt,
  bool includeSearchInfo = true,
}) {
  return MomentSummaryDto(
    photoId: 'photo-1',
    imageUrl: 'https://example.com/photo.jpg',
    aiTitle: '비가 그친 골목의 빛',
    status: status,
    registeredAt: DateTime.utc(2026, 9, 15, 10),
    searchExpiresAt: includeSearchInfo
        ? searchExpiresAt ??
              (status.toUpperCase() == 'SEARCHING'
                  ? DateTime.utc(2026, 9, 22, 10)
                  : null)
        : null,
    remainingDays: includeSearchInfo
        ? remainingDays ?? (status.toUpperCase() == 'SEARCHING' ? 4 : null)
        : null,
    matchId: matchId,
    matchedAt: matchedAt,
  );
}
