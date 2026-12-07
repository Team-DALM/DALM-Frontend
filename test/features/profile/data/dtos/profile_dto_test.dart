import 'package:dalm/features/profile/data/dtos/profile_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('vision이 없으면 시선 분석을 null로 파싱한다', () {
    final dto = ProfileDto.fromJson(_profileJson());

    expect(dto.vision, isNull);
  });

  test('AI 시선 분석 값을 파싱한다', () {
    final dto = ProfileDto.fromJson(
      _profileJson(
        vision: {
          'month': 'August',
          'summary': '빛이 머무는 공간을 자주 담았어요.',
          'keywords': ['공간', '저녁빛'],
          'metrics': [
            {'label': '따뜻한 빛', 'value': 68},
            {'label': '대각선 구도', 'value': 54},
          ],
        },
      ),
    );

    expect(dto.vision?.month, 'August');
    expect(dto.vision?.summary, '빛이 머무는 공간을 자주 담았어요.');
    expect(dto.vision?.keywords, ['공간', '저녁빛']);
    expect(dto.vision?.metrics.first.label, '따뜻한 빛');
    expect(dto.vision?.metrics.first.value, 68);
  });
}

Map<String, dynamic> _profileJson({Map<String, dynamic>? vision}) {
  return {
    'id': 'profile-id',
    'nickname': '평행한 여행자 02',
    'created_at': '2026-08-01T00:00:00Z',
    'stats': {
      'photo_count': 23,
      'match_count': 6,
      'received_postcard_count': 4,
    },
    if (vision != null) 'vision': vision,
  };
}
