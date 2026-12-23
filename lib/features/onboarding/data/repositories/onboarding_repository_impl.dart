import 'dart:math';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:dalm/features/onboarding/data/nickname_words.dart';
import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';
import 'package:dalm/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:dalm/l10n/l10n.dart';

final class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(
    this._remoteDataSource, {
    Random? random,
    String Function()? languageCode,
  }) : _random = random ?? Random.secure(),
       _languageCode = languageCode ?? (() => DalmL10n.current.localeName);

  final OnboardingRemoteDataSource _remoteDataSource;
  final Random _random;

  /// 닉네임을 만들 언어. 기본은 지금 화면 언어.
  final String Function() _languageCode;

  /// 한 번 가입할 때 보내 보는 최대 횟수.
  static const _maxNicknameAttempts = 12;

  /// 마지막 몇 번은 이름 뒤에 두 자리 숫자를 붙여 겹칠 일을 거의 없앤다.
  static const _numberedAttempts = 4;

  /// 한국어 닉네임 전체. 테스트와 미리보기에서 쓴다.
  static List<String> get nicknames => NicknameWords.korean.all;

  @override
  Future<void> complete(OnboardingConsents consents) async {
    final candidates = _candidates();
    for (var index = 0; index < candidates.length; index++) {
      try {
        await _remoteDataSource.complete(
          nickname: candidates[index],
          consents: consents,
        );
        return;
      } on NetworkException catch (error) {
        if (error.statusCode != 409 || error.code != 'NICKNAME_CONFLICT') {
          rethrow;
        }
        if (index == candidates.length - 1) {
          rethrow;
        }
      }
    }
  }

  /// 보낼 이름 후보. 앞쪽은 단어 두 개로만, 마지막 몇 개는 숫자를 붙인다.
  List<String> _candidates() {
    final words = NicknameWords.of(_languageCode());
    final names = words.all..shuffle(_random);
    final plain = names.take(_maxNicknameAttempts - _numberedAttempts);
    final numbered = <String>[];
    for (final name in names.skip(plain.length)) {
      if (numbered.length == _numberedAttempts) break;
      final candidate = words.numbered(name, 10 + _random.nextInt(90));
      if (candidate != null) numbered.add(candidate);
    }
    return [...plain, ...numbered];
  }
}
