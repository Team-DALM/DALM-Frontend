import 'package:dalm/features/photo/presentation/states/photo_upload_failure.dart';

final class PhotoUploadFailureRouteArgs {
  const PhotoUploadFailureRouteArgs({
    required this.imagePath,
    required this.failure,
  });

  final String imagePath;
  final PhotoUploadFailure failure;
}
