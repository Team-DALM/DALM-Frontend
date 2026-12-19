import 'dart:async';

import 'package:dalm/features/photo/domain/entities/photo_upload_result.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_status.dart';
import 'package:dalm/features/photo/domain/repositories/photo_upload_repository.dart';

/// 시도마다 [failures]를 차례로 던지고, 다 쓰면 [complete]를 기다린다.
final class ScriptedPhotoUploadRepository implements PhotoUploadRepository {
  ScriptedPhotoUploadRepository({List<Object> failures = const []})
    : _failures = [...failures];

  final List<Object> _failures;
  var calls = 0;
  String? imagePath;
  PhotoUploadProgressCallback? progress;
  Completer<PhotoUploadResult>? _pending;

  void complete([String photoId = 'photo-1']) {
    _pending?.complete(
      PhotoUploadResult(
        photoId: photoId,
        status: PhotoUploadStatus.validating,
        registeredAt: DateTime.utc(2026, 12, 20),
      ),
    );
  }

  void fail(Object error) => _pending?.completeError(error);

  @override
  Future<PhotoUploadResult> uploadPhoto(
    String imagePath, {
    PhotoUploadProgressCallback? onProgress,
  }) async {
    calls++;
    this.imagePath = imagePath;
    progress = onProgress;
    if (_failures.isNotEmpty) throw _failures.removeAt(0);
    final pending = _pending = Completer<PhotoUploadResult>();
    return pending.future;
  }
}
