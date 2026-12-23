/// 로그인 전 동의 창에서 사용자가 직접 표시한 필수 항목.
final class OnboardingConsents {
  const OnboardingConsents({
    required this.age14Confirmed,
    required this.serviceTermsAgreed,
    required this.privacyPolicyAgreed,
  });

  final bool age14Confirmed;
  final bool serviceTermsAgreed;
  final bool privacyPolicyAgreed;
}
