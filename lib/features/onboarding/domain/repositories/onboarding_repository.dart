import 'package:dalm/features/onboarding/domain/entities/onboarding_consents.dart';

abstract interface class OnboardingRepository {
  Future<void> complete(OnboardingConsents consents);
}
