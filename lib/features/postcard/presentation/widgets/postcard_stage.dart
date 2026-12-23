import 'package:dalm/core/widgets/dalm_spinner.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../match/domain/entities/match_detail.dart';
import 'postcard_backdrop.dart';
import 'postcard_scene.dart';

/// 엽서 화면의 어두운 바탕 위에 쓰는 옅은 글씨.
final postcardStageCaption = DalmTypography.body.copyWith(
  color: DalmColors.textInverse.withValues(alpha: .78),
);

/// 배경에 색을 번지게 할 사진. 매칭을 받지 못했으면 엽서의 작은 사진을 쓴다.
List<String> postcardStagePhotos(
  MatchDetail? match, {
  required bool isLoading,
  String? fallbackUrl,
}) {
  if (match == null) {
    return [if (!isLoading && fallbackUrl != null) fallbackUrl];
  }
  return [
    for (final photo in [match.myPhoto, match.partnerPhoto])
      if (!photo.deleted) photo.imageUrl,
  ];
}

/// 두 장면의 색이 번진 배경 위에 [child]를 얹은 화면.
class PostcardStage extends StatelessWidget {
  const PostcardStage({
    super.key,
    required this.appBar,
    required this.child,
    this.photoUrls = const [],
  });

  final PreferredSizeWidget appBar;
  final Widget child;
  final List<String> photoUrls;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DalmColors.darkBackground,
    extendBodyBehindAppBar: true,
    // 편지지와 봉투를 직접 옮기므로 키보드가 올라와도 화면을 줄이지 않는다.
    resizeToAvoidBottomInset: false,
    appBar: appBar,
    body: Stack(
      fit: StackFit.expand,
      children: [
        PostcardBackdrop(photoUrls: photoUrls),
        child,
      ],
    ),
  );
}

/// 닫힌 봉투 아래에 놓는 안내. 큰 글 한 덩이와 작은 글 한 줄.
///
/// [Stack] 안에 둔다. 글씨를 키우거나 화면이 짧아 넘치면 남은 자리에 맞춰 줄인다.
class PostcardStageMessage extends StatelessWidget {
  const PostcardStageMessage({
    super.key,
    required this.layout,
    required this.title,
    required this.detail,
    this.opacity = 1,
    this.drop = 0,
    this.announce = false,
  });

  final PostcardSceneLayout layout;
  final String title;
  final String detail;
  final double opacity;

  /// 제자리보다 아래로 내려 놓는 거리. 떠오르며 나타날 때 쓴다.
  final double drop;

  /// 화면 낭독 기능이 나타나자마자 읽게 한다.
  final bool announce;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 20,
    right: 20,
    top: layout.closedBottom + 52 * layout.unit,
    bottom: layout.actionBottom,
    child: Semantics(
      liveRegion: announce,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(0, drop),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: layout.size.width - 40,
              child: Column(
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: DalmTypography.serifDisplay.copyWith(
                      fontSize: 25,
                      color: DalmColors.textInverse,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DalmWordText(
                    detail,
                    textAlign: TextAlign.center,
                    style: postcardStageCaption.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class PostcardStageLoading extends StatelessWidget {
  const PostcardStageLoading({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: DalmSpinner(
      size: 24,
      color: DalmColors.textInverse,
      semanticsLabel: context.l10n.coreLoadingContent,
    ),
  );
}

/// 불러오지 못했을 때의 안내. 다시 해 볼 수 없으면 [onRetry]를 비운다.
class PostcardStageFailure extends StatelessWidget {
  const PostcardStageFailure({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DalmWordText(
            message,
            textAlign: TextAlign.center,
            style: DalmTypography.body.copyWith(color: DalmColors.textInverse),
          ),
          if (onRetry case final onRetry?) ...[
            const SizedBox(height: 8),
            PostcardStageAction(
              label: context.l10n.commonRetry,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    ),
  );
}

/// 어두운 바탕 위에 글자만 놓은 행동.
class PostcardStageAction extends StatelessWidget {
  const PostcardStageAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      // 글자 끝이 화면 여백에 맞도록 좌우 여백을 두지 않는다.
      padding: EdgeInsets.zero,
      foregroundColor: DalmColors.textInverse,
      disabledForegroundColor: DalmColors.textInverse.withValues(alpha: .6),
      textStyle: DalmTypography.body.copyWith(fontWeight: FontWeight.w600),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}
