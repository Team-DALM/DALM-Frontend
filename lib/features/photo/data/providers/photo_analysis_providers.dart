import 'package:dalm/core/config/app_config.dart';
import 'package:dalm/core/network/dio_provider.dart';
import 'package:dalm/features/photo/data/datasources/photo_analysis_remote_data_source.dart';
import 'package:dalm/features/photo/data/repositories/fake_photo_analysis_repository.dart';
import 'package:dalm/features/photo/data/repositories/photo_analysis_repository_impl.dart';
import 'package:dalm/features/photo/data/services/photo_status_signals.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/domain/repositories/photo_analysis_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final photoAnalysisRemoteDataSourceProvider =
    Provider<PhotoAnalysisRemoteDataSource>((ref) {
      return DioPhotoAnalysisRemoteDataSource(ref.watch(dioProvider));
    });

/// 사진 푸시가 오면 분석 조회를 앞당기는 신호.
final photoStatusSignalsProvider = Provider<PhotoStatusSignals>((ref) {
  final signals = PhotoStatusSignals();
  ref.onDispose(signals.dispose);
  return signals;
});

final photoAnalysisRepositoryProvider = Provider<PhotoAnalysisRepository>((
  ref,
) {
  // 개발 설정에서만 가짜 분석 결과를 사용한다.
  if (kDebugMode && AppConfig.useFakePhotoAnalysis) {
    final result = AppConfig.fakePhotoAnalysisResult == 'REJECTED'
        ? PhotoAnalysisStatus.rejected
        : PhotoAnalysisStatus.searching;
    return FakePhotoAnalysisRepository(result: result);
  }

  // 기본 실행은 실제 사진 상태 API를 사용한다.
  return PhotoAnalysisRepositoryImpl(
    ref.watch(photoAnalysisRemoteDataSourceProvider),
    statusSignals: ref.watch(photoStatusSignalsProvider).changes,
  );
});

// 화면을 벗어나면 구독을 해제해 상태 조회를 멈춘다.
final photoAnalysisProgressProvider = StreamProvider.autoDispose
    .family<PhotoAnalysisProgress, String>((ref, photoId) {
      return ref.watch(photoAnalysisRepositoryProvider).watchProgress(photoId);
    }, retry: (_, _) => null);
