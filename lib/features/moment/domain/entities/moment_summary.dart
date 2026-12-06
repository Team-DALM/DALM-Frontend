import 'moment_status.dart';

/// 순간들 목록에서 카드 한 개를 표현하는 Entity.
///
/// 탐색 중, 매칭 완료, 만료된 순간에서 공통으로 사용한다.
/// 상태에 따라 일부 값은 null일 수 있다.
enum MomentPostcardStatus {
  received,
  sent,
  notSent,
  waiting,
  receivedRead,
  blocked,
}

final class MomentSummary {
  const MomentSummary({
    required this.photoId,
    required this.imageUrl,
    required this.status,
    required this.registeredAt,
    this.aiTitle,
    this.searchExpiresAt,
    this.remainingDays,
    this.matchId,
    this.matchedAt,
    this.postcardStatus,
  });

  /// 사진 고유 ID.
  ///
  /// 탐색 중이거나 만료된 순간의 상세 화면을 조회할 때 사용한다.
  final String photoId;

  /// 목록 카드에 표시할 사진 주소.
  final String imageUrl;

  /// 순간의 현재 상태.
  final MomentStatus status;

  /// 사진을 등록한 시각.
  ///
  /// 카드의 등록 날짜와 탐색 일차를 계산할 때 사용한다.
  final DateTime registeredAt;

  /// AI가 생성한 사진 제목.
  final String? aiTitle;

  /// 매칭 탐색이 종료되는 시각.
  ///
  /// 탐색 중이 아닌 순간에서는 null일 수 있다.
  final DateTime? searchExpiresAt;

  /// 탐색 종료까지 남은 일수.
  ///
  /// 탐색 중이 아닌 순간에서는 null일 수 있다.
  final int? remainingDays;

  /// 매칭 고유 ID.
  ///
  /// 매칭 완료 상태에서만 존재하며 매칭 상세 조회에 사용한다.
  final String? matchId;

  /// 매칭이 완료된 시각.
  ///
  /// 매칭 완료 상태가 아니면 null이다.
  final DateTime? matchedAt;

  /// 엽서 상태가 제공되지 않은 경우 null.
  final MomentPostcardStatus? postcardStatus;
}
