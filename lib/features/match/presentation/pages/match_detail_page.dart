import 'dart:math' as math;

import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_word_text.dart';
import '../../../home/presentation/view_models/home_view_model.dart';
import '../../data/providers/match_data_providers.dart';
import '../../domain/entities/match_detail.dart';
import '../routes/match_management.dart';
import '../view_models/match_detail_view_model.dart';
import '../widgets/match_joined_photos.dart';
import '../widgets/match_postcard_action.dart';
import '../widgets/match_rating_prompt.dart';
import '../widgets/match_similarity_radar.dart';

import 'package:dalm/core/widgets/dalm_entrance.dart';

class MatchDetailPage extends ConsumerStatefulWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    required this.onPostcardWrite,
    required this.onRate,
    required this.onReportPhoto,
  });

  final String matchId;
  final VoidCallback onPostcardWrite;
  final VoidCallback onRate;
  final VoidCallback onReportPhoto;

  @override
  ConsumerState<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends ConsumerState<MatchDetailPage> {
  String? _viewedMatchId;

  /// 알림이나 순간들에서 바로 열면 공개 화면을 거치지 않는다.
  /// 그래도 홈이 새 매칭으로 남겨 두지 않게 여기서 한 번 확인 기록을 남긴다.
  Future<void> _markViewed(String matchId) async {
    if (!mounted || ref.read(viewedMatchesProvider).contains(matchId)) return;
    // 응답이 오기 전에 화면을 나가도 홈은 다시 불러오게 한다.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await ref.read(markMatchViewedProvider)(matchId);
      if (container.exists(homeViewModelProvider)) {
        await container
            .read(homeViewModelProvider.notifier)
            .refreshAfterChange();
      }
    } catch (_) {
      // 확인 기록에 실패해도 이미 불러온 상세는 볼 수 있다.
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchId = widget.matchId;
    final provider = matchDetailViewModelProvider(matchId);
    final state = ref.watch(provider);
    // 다 불러오면 사진이 화면 위를 덮는 먹색 화면으로 바뀐다.
    if (state case AsyncData(value: final detail?)) {
      if (_viewedMatchId != matchId) {
        _viewedMatchId = matchId;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _markViewed(matchId),
        );
      }
      return _MatchDetailContent(
        detail: detail,
        onPostcardWrite: widget.onPostcardWrite,
        onRate: widget.onRate,
        onMore: () => openMatchManagement(
          context,
          ref,
          matchId: matchId,
          partner: detail.partner,
          onRate: widget.onRate,
          onReportPhoto: widget.onReportPhoto,
        ),
      );
    }
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: context.l10n.matchDetailTitle,
        showBackButton: true,
      ),
      body: SafeArea(
        top: false,
        child: DalmEntrance(
          key: ValueKey(state.hasValue),
          child: state.when(
            loading: () =>
                const DalmLoadingSkeleton(DalmLoadingLayout.matchDetail),
            error: (error, stackTrace) => _ErrorContent(
              message: context.l10n.matchDetailLoadFailed,
              onRetry: () => ref.invalidate(provider),
            ),
            data: (_) => _ErrorContent(
              message: context.l10n.matchDetailUnavailable,
              onRetry: () => ref.invalidate(provider),
            ),
          ),
        ),
      ),
    );
  }
}

/// 위 절반은 두 사진, 아래로 먹색에 녹아들며 그래프 → 닮은 이유 → 평가 → 엽서 쓰기.
class _MatchDetailContent extends StatelessWidget {
  const _MatchDetailContent({
    required this.detail,
    required this.onMore,
    required this.onRate,
    required this.onPostcardWrite,
  });
  final MatchDetail detail;
  final VoidCallback onMore;
  final VoidCallback onRate;
  final VoidCallback onPostcardWrite;

  static const _ink = DalmColors.darkBackground;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canSend = detail.postcardPermission == PostcardPermission.canSend;
    // 닮은 이유는 늘 같은 다섯 가지를 같은 순서와 색으로 보여 준다.
    // 서버가 점수를 하나도 주지 않으면 지어내지 않고 줄 자체를 뺀다.
    final scores = detail.similarityScores.isEmpty
        ? const <MatchSimilarityScore>[]
        : [
            for (final (key, label, color) in [
              ('scene', l10n.matchSimilarityScene, DalmColors.onDarkScene),
              (
                'object_action',
                l10n.matchSimilarityObjects,
                DalmColors.onDarkObject,
              ),
              ('composition', l10n.commonComposition, DalmColors.background),
              ('color', l10n.matchSimilarityColor, DalmColors.destructive),
              ('mood', l10n.matchSimilarityMood, DalmColors.emotionalAccent),
            ])
              (label: label, color: color, score: detail.similarityScores[key]),
          ];
    final explanation = detail.explanation.trim().isEmpty
        ? l10n.matchDetailExplanationUnavailable
        : detail.explanation;

    final foundOn = l10n.matchDetailFoundOn(
      dalmMonthDay(detail.matchedAt ?? detail.myPhoto.registeredAt),
    );

    return Scaffold(
      backgroundColor: _ink,
      extendBodyBehindAppBar: true,
      appBar: DalmAppBar(
        title: '',
        showBackButton: true,
        onDark: true,
        onMorePressed: onMore,
      ),
      body: SafeArea(
        top: false,
        child: DalmEntrance(
          child: DalmFixedActions(
            // 한 화면에 다 들어오게: 그래프를 먼저 줄이고(80 → 60),
            // 남는 높이를 사진이 채운다. 그래도 넘치면 스크롤된다.
            body: LayoutBuilder(
              builder: (context, box) {
                final fit = _fit(
                  context,
                  box,
                  explanation: explanation,
                  foundOn: foundOn,
                  headline: l10n.matchDetailHeadline,
                  hasScores: scores.isNotEmpty,
                  permission: detail.postcardPermission,
                );
                final photoHeight = fit.photo;
                return SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: _bottomSpace(canSend)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: photoHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            MatchJoinedPhotos(
                              bleed: true,
                              myImage: AuthenticatedNetworkImageProvider(
                                detail.myImageUrl,
                                size: DalmImageSize.medium,
                              ),
                              partnerImage: AuthenticatedNetworkImageProvider(
                                detail.partnerImageUrl,
                                size: DalmImageSize.medium,
                              ),
                            ),
                            // 위쪽은 상태 표시줄과 뒤로 가기가 읽히게 살짝 어둡게,
                            // 아래쪽 55%는 먹색으로 녹인다.
                            const Align(
                              alignment: Alignment.topCenter,
                              child: SizedBox(
                                height: 120,
                                width: double.infinity,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x66000000),
                                        Color(0x00000000),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: -1,
                              height: photoHeight * .55 + 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      _ink.withValues(alpha: 0),
                                      _ink.withValues(alpha: .7),
                                      _ink,
                                    ],
                                    stops: const [0, .6, 1],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 24,
                              right: 24,
                              bottom: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    foundOn,
                                    // 나의 순간 상세 머리글과 같은 글꼴.
                                    style: _dateStyle,
                                  ),
                                  const SizedBox(height: 8),
                                  DalmWordText(
                                    l10n.matchDetailHeadline,
                                    style: _headlineStyle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (scores.isNotEmpty) ...[
                              MatchSimilarityRadar(
                                scores: scores,
                                onDark: true,
                                maxRadius: fit.radius,
                              ),
                              const SizedBox(height: 16),
                            ],
                            DalmWordText(
                              explanation,
                              textAlign: TextAlign.center,
                              style: _explanationStyle,
                            ),
                            MatchRatingPrompt(onPressed: onRate),
                            if (!canSend) ...[
                              const SizedBox(height: _noticeGap),
                              MatchPostcardAction(
                                permission: detail.postcardPermission,
                                onWrite: onPostcardWrite,
                                onDark: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            actions: canSend
                ? [
                    MatchPostcardAction(
                      permission: detail.postcardPermission,
                      onWrite: onPostcardWrite,
                      onDark: true,
                    ),
                  ]
                : const [],
          ),
        ),
      ),
    );
  }

  static final _dateStyle = DalmTypography.caption.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: DalmColors.textInverse.withValues(alpha: .86),
  );
  static final _headlineStyle = DalmTypography.title.copyWith(
    fontSize: 24,
    height: 1.35,
    color: DalmColors.textInverse,
  );
  static final _explanationStyle = DalmTypography.body.copyWith(
    fontSize: 14,
    height: 1.5,
    color: DalmColors.textInverse.withValues(alpha: .72),
  );

  // 평가 줄은 누르는 높이 안에 이미 여백이 있어 그 아래 간격은 좁게 둔다.
  static const _noticeGap = 12.0;
  static double _bottomSpace(bool canSend) => canSend ? 8 : 24;

  /// 사진 높이와 그래프 반지름을 본문 높이에 맞춘다.
  static ({double photo, double radius}) _fit(
    BuildContext context,
    BoxConstraints box, {
    required String explanation,
    required String foundOn,
    required String headline,
    required bool hasScores,
    required PostcardPermission permission,
  }) {
    final canSend = permission == PostcardPermission.canSend;
    final width = math.max(0.0, box.maxWidth - 40);
    final text = TextPainter(
      text: DalmWordText.span(explanation, _explanationStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    // 사진 아래 여백 20 + 설명 + 평가 줄 + 맨 아래 여백,
    // 보낼 수 없을 때는 그 까닭을 알리는 안내까지.
    final below =
        20 +
        text.height +
        MatchRatingPrompt.heightFor(context, width) +
        _bottomSpace(canSend) +
        (canSend
            ? 0
            : _noticeGap +
                  MatchPostcardAction.darkNoticeHeightFor(
                    context,
                    permission,
                    width,
                  ));
    text.dispose();
    double measure(String value, TextStyle style) {
      final painter = TextPainter(
        text: DalmWordText.span(
          value,
          DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: math.max(0, box.maxWidth - 48));
      final result = painter.height;
      painter.dispose();
      return result;
    }

    // 사진 위 글이 앱 바 뒤로 올라가거나 잘리지 않을 높이.
    final minPhoto =
        MediaQuery.paddingOf(context).top +
        measure(foundOn, _dateStyle) +
        8 +
        measure(headline, _headlineStyle) +
        12;
    final height = box.maxHeight;
    if (!height.isFinite) return (photo: 360, radius: 80);
    final ideal = math.max(height * .56, 260.0);
    if (!hasScores) {
      return (
        photo: math.max(height - below, math.max(260.0, minPhoto)),
        radius: 80,
      );
    }
    double radar(double r) => MatchSimilarityRadar.heightFor(context, r) + 16;
    final room = height - below - ideal;
    final unit = radar(1) - radar(0);
    final radius = ((room - radar(0)) / unit).clamp(60.0, 80.0);
    final photo = math.max(height - below - radar(radius), 216.0);
    return (
      photo: math.max(math.min(photo, height * .62), minPhoto),
      radius: radius,
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DalmWordText(
              message,
              textAlign: TextAlign.center,
              style: DalmTypography.body.copyWith(
                fontSize: 15,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              child: DalmButton(
                label: context.l10n.commonRetry,
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
