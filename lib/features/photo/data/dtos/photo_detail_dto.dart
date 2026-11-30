import '../../domain/entities/photo_upload_status.dart';

/// 사진 상태·상세 조회 응답에서 분석 흐름에 필요한 데이터
final class PhotoDetailDto {
  const PhotoDetailDto({
    required this.status,
    this.rejectionCode,
    this.rejectionMessage,
  });

  final PhotoUploadStatus status;
  final String? rejectionCode;
  final String? rejectionMessage;

  factory PhotoDetailDto.fromJson(Map<String, dynamic> json) {
    final rejection = json['rejection'];

    return PhotoDetailDto(
      status: PhotoUploadStatus.fromWireValue(json['status'] as String),
      rejectionCode: rejection is Map ? rejection['code'] as String? : null,
      rejectionMessage: rejection is Map
          ? rejection['message'] as String?
          : null,
    );
  }
}
