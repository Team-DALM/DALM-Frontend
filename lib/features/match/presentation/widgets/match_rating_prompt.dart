import 'dart:math' as math;

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';

/// 닮은 이유 아래에 두는 한 줄 질문. 누르면 평가 화면으로 간다.
///
/// 엽서 쓰기보다 눈에 띄지 않게 바탕 없이 글씨만 둔다.
class MatchRatingPrompt extends StatelessWidget {
  const MatchRatingPrompt({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const _minHeight = 44.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
  static const _iconSize = 16.0;

  static final _color = DalmColors.textInverse.withValues(alpha: .72);
  static final _style = DalmTypography.body.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  /// 너비가 [maxWidth]일 때의 높이. 한 화면에 맞춰 사진 높이를 정할 때 쓴다.
  static double heightFor(BuildContext context, double maxWidth) {
    final text =
        TextPainter(
          text: TextSpan(
            text: context.l10n.matchDetailRatePrompt,
            style: _style,
          ),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(
          maxWidth: math.max(0, maxWidth - _padding.horizontal - _iconSize),
        );
    final height = text.height + _padding.vertical;
    text.dispose();
    return math.max(height, _minHeight);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(88, _minHeight),
          padding: _padding,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: _color,
          textStyle: _style,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                context.l10n.matchDetailRatePrompt,
                textAlign: TextAlign.center,
              ),
            ),
            Icon(CupertinoIcons.chevron_right, size: _iconSize, color: _color),
          ],
        ),
      ),
    );
  }
}
