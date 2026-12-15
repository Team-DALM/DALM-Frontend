import 'package:dalm/features/moment/data/dtos/monthly_moment_summary_dto.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('특징 태그는 서버가 준 표시 이름으로, 없으면 한국어 태그로 보여 준다', () {
    final dto = MonthlyMomentSummaryDto.fromJson({
      'month': '2026-12',
      'photo_count': 3,
      'analyzed_photo_count': 3,
      'registration_hours': <String, int>{},
      'feature_counts': {
        'scene': {'골목': 3},
        'mood': {'차분한': 2},
        'objects': {'커피': 1},
      },
      'feature_labels': {
        'scene': {'골목': 'alley'},
        'mood': {'차분한': 'calm'},
        // 번역이 빈 값이면 버리고 태그를 쓴다.
        'objects': {'커피': ' '},
      },
    });
    final summary = MonthlyMomentSummary(
      month: dto.month,
      photoCount: dto.photoCount,
      analyzedPhotoCount: dto.analyzedPhotoCount,
      registrationHours: dto.registrationHours,
      featureCounts: dto.featureCounts,
      featureLabels: dto.featureLabels,
    );

    final features = summary.topFeatures;
    expect(features.map((f) => f.tag), ['골목', '차분한', '커피']);
    expect(features.map((f) => f.label), ['alley', 'calm', '커피']);
    expect(features.map((f) => f.category), ['scene', 'mood', 'objects']);
  });

  test('옛 서버처럼 feature_labels가 없으면 한국어 태그를 그대로 쓴다', () {
    final dto = MonthlyMomentSummaryDto.fromJson({
      'month': '2026-12',
      'photo_count': 1,
      'analyzed_photo_count': 1,
      'feature_counts': {
        'scene': {'골목': 1},
      },
    });

    expect(dto.featureLabels, isEmpty);
    final summary = MonthlyMomentSummary(
      month: dto.month,
      photoCount: dto.photoCount,
      analyzedPhotoCount: dto.analyzedPhotoCount,
      registrationHours: dto.registrationHours,
      featureCounts: dto.featureCounts,
    );
    expect(summary.topFeatures.single.label, '골목');
  });
}
