import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_photo_pair.dart';

/// 엽서 사진 양옆 여백. 엽서 쓰기 카드의 안쪽 여백이다.
///
/// 주고받은 엽서 화면도 사진 양옆에 같은 여백을 둬서, 두 화면의 사진이
/// 어느 기기에서나 같은 크기로 보이게 한다. 두 화면 모두 화면 가장자리
/// 여백 20을 더해 사진 두 장의 폭은 (화면 폭 - 84)이다.
///
/// 그래서 폭이 384pt보다 좁은 기기(iPhone SE·mini 375pt, 360dp 안드로이드)에서는
/// 주고받은 엽서의 사진이 예전(한 장 146pt)보다 조금 작아진다. 엽서 쓰기 카드의
/// 안쪽 여백을 그대로 두고 두 화면을 같은 크기로 맞추려면 이 폭이 최대다.
const postcardPhotoInset = 22.0;

/// 엽서 쓰기와 주고받은 엽서에서 같은 크기로 보여 주는 나와 상대의 사진.
class PostcardPhotoPair extends StatelessWidget {
  const PostcardPhotoPair({
    super.key,
    required this.leftImage,
    required this.rightImage,
    this.captions,
  });

  final ImageProvider leftImage;
  final ImageProvider rightImage;

  /// 사진 아래 이름표(왼쪽, 오른쪽). 엽서 쓰기에서만 쓴다.
  final (String, String)? captions;

  /// 태블릿처럼 넓은 화면에서 사진이 지나치게 커지지 않게 막는 폭.
  static const maxWidth = 360.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final captions = this.captions;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DalmPhotoPair(
              leftImage: leftImage,
              rightImage: rightImage,
              status: DalmPhotoPairStatus.revealed,
              imageAspectRatio: 3 / 4,
              gap: _gap,
            ),
            if (captions != null) ...[
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(child: _PhotoCaption(captions.$1)),
                  const SizedBox(width: _gap),
                  Expanded(child: _PhotoCaption(captions.$2)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhotoCaption extends StatelessWidget {
  const _PhotoCaption(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    // 기본 글자 크기에서는 세 언어 모두 한 줄에 들어간다. 글자를 크게 키운
    // 기기에서 사진 반쪽 폭을 넘으면 두 줄로 꺾이지 않게 살짝 줄인다.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: DalmTypography.caption.copyWith(color: DalmColors.textSecondary),
      ),
    );
  }
}
