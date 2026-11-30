final class PhotoRejectedRouteArgs {
  const PhotoRejectedRouteArgs({
    required this.imagePath,
    required this.photoId,
    this.rejectionCode,
    this.rejectionMessage,
  });

  final String imagePath;
  final String photoId;
  final String? rejectionCode;
  final String? rejectionMessage;
}
