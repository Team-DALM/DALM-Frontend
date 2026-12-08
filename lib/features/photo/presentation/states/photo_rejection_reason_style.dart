import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:flutter/material.dart';

final class PhotoRejectionReasonStyle {
  const PhotoRejectionReasonStyle({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  factory PhotoRejectionReasonStyle.fromCode(String code) {
    return switch (code) {
      'TOO_BLURRY' => const PhotoRejectionReasonStyle(
        label: '낮은 선명도',
        foreground: DalmColors.emotionalAccent,
        background: DalmColors.rejectionBlurBackground,
      ),
      'TOO_DARK' => const PhotoRejectionReasonStyle(
        label: '빛 정보 부족',
        foreground: DalmColors.destructive,
        background: DalmColors.rejectionDarkBackground,
      ),
      'SCREENSHOT' => const PhotoRejectionReasonStyle(
        label: '화면 캡처 이미지',
        foreground: DalmColors.secondaryAction,
        background: DalmColors.rejectionScreenshotBackground,
      ),
      'TEXT_DOMINANT' => const PhotoRejectionReasonStyle(
        label: '글자 비중이 높음',
        foreground: DalmColors.matched,
        background: DalmColors.rejectionTextBackground,
      ),
      'QR_OR_BARCODE' => const PhotoRejectionReasonStyle(
        label: 'QR·바코드 포함',
        foreground: DalmColors.searching,
        background: DalmColors.rejectionQrBackground,
      ),
      'SENSITIVE_INFORMATION' => const PhotoRejectionReasonStyle(
        label: '개인정보 포함',
        foreground: DalmColors.success,
        background: DalmColors.rejectionSensitiveBackground,
      ),
      'SEXUAL_OR_VIOLENT' => const PhotoRejectionReasonStyle(
        label: '부적절한 콘텐츠',
        foreground: DalmColors.textInk,
        background: DalmColors.rejectionUnsafeBackground,
      ),
      'ADVERTISEMENT' => const PhotoRejectionReasonStyle(
        label: '광고성 이미지',
        foreground: DalmColors.textWarm,
        background: DalmColors.rejectionAdBackground,
      ),
      'VALIDATION_FAILED' => const PhotoRejectionReasonStyle(
        label: '일시적인 검증 오류',
        foreground: DalmColors.secondaryAction,
        background: DalmColors.rejectionScreenshotBackground,
      ),
      'DUPLICATE_PHOTO' => const PhotoRejectionReasonStyle(
        label: '중복 사진',
        foreground: DalmColors.navigationInactive,
        background: DalmColors.rejectionDuplicateBackground,
      ),
      _ => const PhotoRejectionReasonStyle(
        label: '사진 검증 실패',
        foreground: DalmColors.secondaryAction,
        background: DalmColors.rejectionScreenshotBackground,
      ),
    };
  }
}
