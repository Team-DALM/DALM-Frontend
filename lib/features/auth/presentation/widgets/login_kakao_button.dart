import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dalm/app/theme/dalm_radius.dart';
import 'package:dalm/l10n/l10n.dart';

class LoginKakaoButton extends StatelessWidget {
  const LoginKakaoButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  /// Apple 버튼의 로고 높이(버튼 높이 56의 0.43배)와 같게 맞춘다.
  static const _iconSize = 24.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        // 로그인 중 버튼 비활성화하여 중복 요청 방지
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: DalmColors.kakao,
          disabledBackgroundColor: DalmColors.kakao,
          foregroundColor: DalmColors.kakaoText,
          disabledForegroundColor: DalmColors.kakaoText,
          elevation: 0,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          // DalmButton·Apple 버튼과 같은 모서리로 맞춘다.
          shape: DalmRadius.buttonShape,
        ),
        // 로그인 중 로딩 표시
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: DalmColors.kakaoText,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/login_kakao.svg',
                    width: _iconSize,
                    height: _iconSize,
                  ),
                  const SizedBox(width: 8),
                  Text(context.l10n.authLoginKakaoButton),
                ],
              ),
      ),
    );
  }
}
