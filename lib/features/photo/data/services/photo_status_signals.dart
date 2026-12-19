import 'dart:async';

/// 사진 상태가 바뀌었다는 신호(푸시 등)를 사진 분석 조회에 전달합니다.
///
/// 앱이 켜져 있을 때 서버가 VALIDATION_PASSED 같은 사진 푸시를 보내면,
/// 다음 폴링 주기를 기다리지 않고 바로 상태를 다시 조회하게 합니다.
final class PhotoStatusSignals {
  final _controller = StreamController<String>.broadcast();

  /// 상태가 바뀐 사진의 id.
  Stream<String> get changes => _controller.stream;

  void notifyChanged(String photoId) {
    final id = photoId.trim();
    if (id.isEmpty || _controller.isClosed) return;
    _controller.add(id);
  }

  Future<void> dispose() => _controller.close();
}
