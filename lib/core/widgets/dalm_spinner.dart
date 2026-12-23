import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';

import '../../app/theme/dalm_colors.dart';
import '../../l10n/l10n.dart';

/// 잠깐 기다리는 동안 보이는 작은 표시. 버튼, 목록 끝, 사진 위에서 같은 모양을 쓴다.
class DalmSpinner extends StatelessWidget {
  const DalmSpinner({
    super.key,
    this.size = 20,
    this.color = DalmColors.textSecondary,
    this.semanticsLabel,
  });

  /// 가로와 세로 길이.
  final double size;
  final Color color;

  /// 없으면 '불러오는 중'으로 읽는다.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel ?? context.l10n.coreLoading,
      child: CupertinoActivityIndicator(radius: size / 2, color: color),
    );
  }
}
