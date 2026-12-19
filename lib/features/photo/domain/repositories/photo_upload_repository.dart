import '../entities/photo_upload_result.dart';

/// 업로드 진행률 콜백. 보낸 바이트와 전체 바이트를 받는다.
typedef PhotoUploadProgressCallback = void Function(
  int sentBytes,
  int totalBytes,
);

/// 크롭 사진 업로드 규격
abstract interface class PhotoUploadRepository {
  Future<PhotoUploadResult> uploadPhoto(
    String imagePath, {
    PhotoUploadProgressCallback? onProgress,
  });
}
