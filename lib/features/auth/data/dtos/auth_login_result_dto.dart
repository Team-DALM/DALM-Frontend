import 'package:dalm/core/network/dto/token_pair_dto.dart';
import 'package:dalm/l10n/l10n.dart';

final class AuthLoginResultDto {
  const AuthLoginResultDto({
    required this.tokens,
    required this.onboardingRequired,
  });

  final TokenPairDto tokens;
  final bool onboardingRequired;

  factory AuthLoginResultDto.fromJson(Map<String, dynamic> json) {
    final tokens = json['tokens'];

    if (tokens is! Map || json['onboarding_required'] is! bool) {
      throw FormatException(DalmL10n.current.authLoginInvalidResponse);
    }

    return AuthLoginResultDto(
      tokens: TokenPairDto.fromJson(Map<String, dynamic>.from(tokens)),
      onboardingRequired: json['onboarding_required'] as bool,
    );
  }
}
