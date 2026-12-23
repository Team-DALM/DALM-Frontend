import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_photo_fade.dart';
import 'package:flutter/material.dart';

/// 월별 시선의 머리: 나 탭 달 카드와 같은 사진을 화면 맨 위까지 채우고
/// 아래쪽 어둠 위에 달·장수와 두 줄 제목을 흰 글씨로 얹는다.
class ProfileVisionHero extends StatelessWidget {
  const ProfileVisionHero({
    super.key,
    required this.coverUrl,
    required this.meta,
    required this.headline,
  });

  /// 그 달 첫 사진. 없으면 먹색 바탕만 깐다.
  final String? coverUrl;
  final String meta;
  final String headline;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    return ColoredBox(
      color: DalmColors.primaryAction,
      child: Stack(
        children: [
          if (coverUrl case final url? when url.isNotEmpty)
            Positioned.fill(
              child: Image(
                image: AuthenticatedNetworkImageProvider(
                  url,
                  size: DalmImageSize.medium,
                ),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                frameBuilder: dalmPhotoFade,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x80000000),
                    Color(0x00000000),
                    Color(0x26000000),
                    Color(0xC2000000),
                  ],
                  stops: [0, .32, .55, 1],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 52, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta,
                  style: DalmTypography.caption.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: DalmColors.textInverse.withValues(alpha: .86),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  headline,
                  style: DalmTypography.title.copyWith(
                    fontSize: 24,
                    height: 1.35,
                    color: DalmColors.textInverse,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
