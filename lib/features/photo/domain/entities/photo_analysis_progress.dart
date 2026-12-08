enum PhotoAnalysisStatus {
  validating,
  searching,
  matched,
  expired,
  deleted,
  rejected,
}

final class PhotoAnalysisProgress {
  const PhotoAnalysisProgress({
    required this.status,
    required this.progress,
    required this.activeStep,
    this.rejectionCode,
    this.rejectionMessage,
  });

  final PhotoAnalysisStatus status;
  final double progress;
  final int activeStep;
  final String? rejectionCode;
  final String? rejectionMessage;

  bool get isComplete => status != PhotoAnalysisStatus.validating;
}
