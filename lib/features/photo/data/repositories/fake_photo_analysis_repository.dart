import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/features/photo/domain/repositories/photo_analysis_repository.dart';

final class FakePhotoAnalysisRepository implements PhotoAnalysisRepository {
  const FakePhotoAnalysisRepository({
    this.result = PhotoAnalysisStatus.searching,
    this.stepDuration = const Duration(milliseconds: 900),
  });

  final PhotoAnalysisStatus result;
  final Duration stepDuration;

  static const _steps = [
    (progress: 0.16, activeStep: 0),
    (progress: 0.38, activeStep: 1),
    (progress: 0.64, activeStep: 1),
    (progress: 0.86, activeStep: 2),
  ];

  @override
  Future<void> deletePhoto(String photoId) async {}

  @override
  Stream<PhotoAnalysisProgress> watchProgress(String photoId) async* {
    for (final step in _steps) {
      yield PhotoAnalysisProgress(
        status: PhotoAnalysisStatus.validating,
        progress: step.progress,
        activeStep: step.activeStep,
      );
      await Future<void>.delayed(stepDuration);
    }

    yield PhotoAnalysisProgress(
      status: result,
      progress: 1,
      activeStep: 3,
      rejectionCode: result == PhotoAnalysisStatus.rejected
          ? 'TOO_BLURRY'
          : null,
      // 서버는 거절 사유를 요청 언어로 준다(DALM-Backend app/i18n.py의 TOO_BLURRY).
      rejectionMessage: result == PhotoAnalysisStatus.rejected
          ? switch (DalmL10n.current.localeName) {
              'en' => 'The photo is too blurry.',
              'ja' => '写真がぼやけすぎています。',
              _ => '사진이 너무 흐립니다.',
            }
          : null,
    );
  }
}
