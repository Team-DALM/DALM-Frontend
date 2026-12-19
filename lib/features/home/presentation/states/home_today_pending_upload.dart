/// 아직 서버에 닿지 않은 오늘의 사진. 홈 오늘 카드가 서버 상태 대신 보여 준다.
final class HomeTodayPendingUpload {
  const HomeTodayPendingUpload({
    required this.imagePath,
    required this.status,
    this.percent = 0,
  });

  /// 기기에 있는 사진 파일 경로.
  final String imagePath;
  final HomeTodayPendingUploadStatus status;

  /// 올리는 중일 때 보낸 비율(%).
  final int percent;
}

enum HomeTodayPendingUploadStatus { uploading, retrying, failed }
