/// `GET /v1/photos/{id}/analysis-progress` 응답.
///
/// 서버 단계는 검증 → 특징 추출 순서다. 작업 기록이 없으면 모두 null이다.
final class PhotoAnalysisProgressDto {
  const PhotoAnalysisProgressDto({
    this.validationStatus,
    this.embeddingStatus,
    this.progressPercent,
  });

  factory PhotoAnalysisProgressDto.fromJson(Map<String, dynamic> json) {
    return PhotoAnalysisProgressDto(
      validationStatus: json['validation_status'] as String?,
      embeddingStatus: json['embedding_status'] as String?,
      progressPercent: (json['progress_percent'] as num?)?.toInt(),
    );
  }

  /// PENDING | PROCESSING | PASSED | REJECTED | FAILED | null
  final String? validationStatus;

  /// PENDING | PROCESSING | COMPLETED | FAILED | null
  final String? embeddingStatus;

  /// 0 | 50 | 100 | null
  final int? progressPercent;

  /// 기록이 없어 서버 단계를 알 수 없다.
  bool get isUnknown => validationStatus == null && embeddingStatus == null;

  /// 검증을 통과했다.
  bool get validationPassed => validationStatus == 'PASSED';

  /// 특징 추출이 끝났다(실패도 더 기다릴 것이 없으므로 끝난 것으로 본다).
  bool get embeddingFinished =>
      embeddingStatus == 'COMPLETED' || embeddingStatus == 'FAILED';
}
