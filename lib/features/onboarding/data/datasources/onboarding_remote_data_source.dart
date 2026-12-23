import 'package:dalm/core/network/execute_api_call.dart';
import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';
import 'package:dio/dio.dart';

abstract interface class OnboardingRemoteDataSource {
  Future<void> complete({
    required String nickname,
    required OnboardingConsents consents,
  });
}

final class DioOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  const DioOnboardingRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> complete({
    required String nickname,
    required OnboardingConsents consents,
  }) {
    return executeApiCall(() async {
      await _dio.post<void>(
        'users/onboarding',
        data: FormData.fromMap({
          'nickname': nickname,
          'service_terms_agreed': consents.serviceTermsAgreed,
          'privacy_policy_agreed': consents.privacyPolicyAgreed,
          'age_14_confirmed': consents.age14Confirmed,
          'marketing_agreed': false,
          'service_terms_version': '1.0',
          'privacy_policy_version': '1.0',
        }),
      );
    });
  }
}
