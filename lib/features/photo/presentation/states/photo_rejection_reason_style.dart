/// 거절 코드를 사용자에게 보여 줄 짧은 사유로 바꾼다.
final class PhotoRejectionReasonStyle {
  const PhotoRejectionReasonStyle({required this.label});

  final String label;

  factory PhotoRejectionReasonStyle.fromCode(String code) {
    return PhotoRejectionReasonStyle(
      label: switch (code) {
        'TOO_BLURRY' => '낮은 선명도',
        'TOO_DARK' => '빛 정보 부족',
        'SCREENSHOT' => '화면 캡처 이미지',
        'TEXT_DOMINANT' => '글자 비중이 높음',
        'QR_OR_BARCODE' => 'QR·바코드 포함',
        'SENSITIVE_INFORMATION' => '개인정보 포함',
        'SEXUAL_OR_VIOLENT' => '부적절한 콘텐츠',
        'ADVERTISEMENT' => '광고성 이미지',
        'VALIDATION_FAILED' => '일시적인 검증 오류',
        'DUPLICATE_PHOTO' => '중복 사진',
        _ => '사진을 확인하지 못했어요',
      },
    );
  }
}
