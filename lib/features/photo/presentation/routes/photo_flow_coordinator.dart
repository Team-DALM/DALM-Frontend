import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/domain/entities/photo_upload_result.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_failure.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_source_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'photo_analysis_route_args.dart';
import 'photo_record_route_args.dart';
import 'photo_rejected_route_args.dart';
import 'photo_upload_failure_route_args.dart';

/// 사진 등록 흐름의 화면 전환과 route 인자 구성을 한곳에서 관리합니다.
abstract final class PhotoFlowCoordinator {
  /// 지금 화면 위에 창을 열어 사진을 받고, 고르면 자르기로 이어 간다.
  static Future<void> choosePhoto(BuildContext context) async {
    final imagePath = await showPhotoSourceSheet(context);
    if (imagePath == null || !context.mounted) return;
    openCrop(context, imagePath);
  }

  static void openCrop(BuildContext context, String imagePath) {
    context.push(AppRoutes.photoCrop, extra: imagePath);
  }

  /// 사진을 올리며 분석을 기다리는 화면을 홈 위에 연다.
  ///
  /// 사진 고르기·자르기 화면을 쌓아 두지 않으므로 뒤로 가면 홈이다.
  static void openUploading(BuildContext context) {
    context.go(AppRoutes.photoUploading);
  }

  static void openAnalysis(
    BuildContext context, {
    required String imagePath,
    required PhotoUploadResult uploadResult,
  }) {
    context.pushReplacement(
      AppRoutes.photoAnalysis,
      extra: PhotoAnalysisRouteArgs(
        imagePath: imagePath,
        uploadResult: uploadResult,
      ),
    );
  }

  static void openUploadFailure(
    BuildContext context, {
    required String imagePath,
    required PhotoUploadFailure failure,
  }) {
    context.pushReplacement(
      AppRoutes.photoUploadFailure,
      extra: PhotoUploadFailureRouteArgs(
        imagePath: imagePath,
        failure: failure,
      ),
    );
  }

  /// 홈 카드에서 업로드 실패 화면을 연다. 홈은 그대로 둔다.
  static void openUploadFailureFromHome(
    BuildContext context, {
    required String imagePath,
    required PhotoUploadFailure failure,
  }) {
    context.push(
      AppRoutes.photoUploadFailure,
      extra: PhotoUploadFailureRouteArgs(
        imagePath: imagePath,
        failure: failure,
      ),
    );
  }

  static bool openAnalysisResult(
    BuildContext context, {
    required PhotoAnalysisProgress progress,
    required String imagePath,
    required String photoId,
  }) {
    if (progress.progress < 1) return false;

    switch (progress.status) {
      case PhotoAnalysisStatus.searching:
        context.pushReplacement(
          AppRoutes.photoRecord,
          extra: PhotoRecordRouteArgs(imagePath: imagePath, photoId: photoId),
        );
        return true;
      case PhotoAnalysisStatus.rejected:
        context.pushReplacement(
          AppRoutes.photoRejected,
          extra: PhotoRejectedRouteArgs(
            imagePath: imagePath,
            photoId: photoId,
            rejectionCode: progress.rejectionCode,
            rejectionMessage: progress.rejectionMessage,
          ),
        );
        return true;
      case PhotoAnalysisStatus.matched:
      case PhotoAnalysisStatus.expired:
      case PhotoAnalysisStatus.deleted:
        context.go(AppRoutes.home);
        return true;
      case PhotoAnalysisStatus.validating:
        return false;
    }
  }
}
