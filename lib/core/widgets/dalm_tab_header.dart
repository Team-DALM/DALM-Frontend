import 'package:flutter/material.dart';

import '../../app/theme/dalm_colors.dart';
import '../../app/theme/dalm_typography.dart';

/// 탭 화면 맨 위의 제목 줄. 세 탭에서 같은 자리에 오도록 여백과 높이를 고정한다.
///
/// 하단 바에는 이름이 없으므로 어느 탭인지는 이 제목이 알려 준다.
class DalmTabHeader extends StatelessWidget {
  const DalmTabHeader({super.key, required this.title, this.trailing});

  final String title;

  /// 제목 오른쪽에 두는 것(기간 선택, 설정 등).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // 구역 이름("탐색 중 3")과 같은 굵은 본문 글씨를 크게 쓴다.
                  style: DalmTypography.title.copyWith(
                    color: DalmColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
