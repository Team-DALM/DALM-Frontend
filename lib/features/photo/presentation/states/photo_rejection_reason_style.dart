import 'package:dalm/l10n/l10n.dart';

/// 거절 코드를 사용자에게 보여 줄 짧은 사유로 바꾼다.
final class PhotoRejectionReasonStyle {
  const PhotoRejectionReasonStyle.fromCode(this.code);

  final String code;

  /// 화면 밖에서 쓰는 현재 언어의 사유.
  String get label => labelFor(DalmL10n.current);

  /// [l10n] 언어로 쓴 사유. 위젯에서는 `context.l10n`을 넘긴다.
  String labelFor(AppLocalizations l10n) {
    return switch (code) {
      'TOO_BLURRY' => l10n.photoRejectionReasonTooBlurry,
      'TOO_DARK' => l10n.photoRejectionReasonTooDark,
      'SCREENSHOT' => l10n.photoRejectionReasonScreenshot,
      'TEXT_DOMINANT' => l10n.photoRejectionReasonTextDominant,
      'QR_OR_BARCODE' => l10n.photoRejectionReasonQrOrBarcode,
      'SENSITIVE_INFORMATION' => l10n.photoRejectionReasonSensitiveInformation,
      'SEXUAL_OR_VIOLENT' => l10n.photoRejectionReasonSexualOrViolent,
      'ADVERTISEMENT' => l10n.photoRejectionReasonAdvertisement,
      'VALIDATION_FAILED' => l10n.photoRejectionReasonValidationFailed,
      'DUPLICATE_PHOTO' => l10n.photoRejectionReasonDuplicatePhoto,
      _ => l10n.commonPhotoCheckFailed,
    };
  }
}
