import 'dart:math';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:dalm/features/onboarding/domain/repositories/onboarding_repository.dart';

final class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._remoteDataSource, {Random? random})
    : _random = random ?? Random.secure();

  final OnboardingRemoteDataSource _remoteDataSource;
  final Random _random;

  static const _scenes = [
    '노을빛',
    '새벽',
    '구름',
    '햇살',
    '달빛',
    '비갠골목',
    '밤하늘',
    '별빛',
    '안개숲',
    '눈내린길',
    '저녁하늘',
    '파란새벽',
    '잔잔한비',
    '아침바람',
    '가을볕',
    '여름밤',
    '겨울숲',
    '초록창가',
    '물결',
    '바다안개',
    '먼산',
    '느린오후',
    '작은정원',
    '고요한호수',
  ];

  static const _companions = [
    '우체통',
    '산책자',
    '수집가',
    '기록자',
    '여행자',
    '관찰자',
    '사진가',
    '편집자',
    '독자',
    '몽상가',
    '탐험가',
    '순례자',
    '작가',
    '이야기꾼',
    '길잡이',
    '나그네',
    '동행자',
    '파수꾼',
    '방랑자',
    '안내자',
    '일기장',
    '사진첩',
    '엽서',
    '필름',
  ];

  static const _maxNicknameAttempts = 12;

  static final nicknames = List<String>.unmodifiable([
    for (final scene in _scenes)
      for (final companion in _companions) '$scene$companion',
  ]);

  @override
  Future<void> complete() async {
    final candidates = nicknames.toList()..shuffle(_random);
    for (var index = 0; index < _maxNicknameAttempts; index++) {
      try {
        await _remoteDataSource.complete(nickname: candidates[index]);
        return;
      } on NetworkException catch (error) {
        if (error.statusCode != 409 || error.code != 'NICKNAME_CONFLICT') {
          rethrow;
        }
        if (index == _maxNicknameAttempts - 1) {
          rethrow;
        }
      }
    }
  }
}
