import 'dart:math' as math;

import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_sheet.dart';
import '../../domain/entities/match_detail.dart';
import '../view_models/match_detail_view_model.dart';
import '../widgets/match_joined_photos.dart';
import '../widgets/match_postcard_action.dart';
import '../widgets/match_similarity_radar.dart';

import 'package:dalm/core/widgets/dalm_entrance.dart';

class MatchDetailPage extends ConsumerWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    required this.onPostcardWrite,
  });

  final String matchId;
  final VoidCallback onPostcardWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = matchDetailViewModelProvider(matchId);
    final state = ref.watch(provider);
    // 다 불러오면 사진이 화면 위를 덮는 먹색 화면으로 바뀐다.
    if (state case AsyncData(value: final detail?)) {
      return _MatchDetailContent(
        detail: detail,
        onPostcardWrite: onPostcardWrite,
        onReportUser: detail.partner == null
            ? null
            : () => openSafetyReport(
                context,
                ref,
                targetType: ReportTargetType.user,
                targetId: detail.partner!.id,
                preview: detail.partner!.nickname,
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

/// 위 절반은 두 사진, 아래로 먹색에 녹아들며 그래프 → 닮은 이유 → 엽서 쓰기.
class _MatchDetailContent extends StatelessWidget {
  const _MatchDetailContent({
    required this.detail,
    this.onReportUser,
    required this.onPostcardWrite,
  });
  final MatchDetail detail;
  final VoidCallback? onReportUser;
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

    return Scaffold(
      backgroundColor: _ink,
      extendBodyBehindAppBar: true,
      appBar: DalmAppBar(
        title: '',
        showBackButton: true,
        onDark: true,
        onMorePressed: onReportUser == null
            ? null
            : () => showDalmSheet<void>(
                context,
                builder: (sheetContext) => DalmSheetFrame(
                  title: l10n.matchDetailSheetTitle,
                  children: [
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: DalmColors.border),
                    DalmSheetRow(
                      title: l10n.matchReportUser,
                      description: l10n.commonReportAlsoBlocks,
                      titleColor: DalmColors.destructive,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        onReportUser!();
                      },
                    ),
                  ],
                ),
              ),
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
                  hasScores: scores.isNotEmpty,
                  canSend: canSend,
                );
                final photoHeight = fit.photo;
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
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
                                    l10n.matchDetailFoundOn(
                                      dalmMonthDay(
                                        detail.matchedAt ??
                                            detail.myPhoto.registeredAt,
                                      ),
                                    ),
                                    // 나의 순간 상세 머리글과 같은 글꼴.
                                    style: DalmTypography.caption.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: DalmColors.textInverse.withValues(
                                        alpha: .86,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.matchDetailHeadline,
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
                            Text(
                              explanation,
                              textAlign: TextAlign.center,
                              style: _explanationStyle,
                            ),
                            if (!canSend) ...[
                              const SizedBox(height: 24),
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

  static final _explanationStyle = DalmTypography.body.copyWith(
    fontSize: 14,
    height: 1.5,
    color: DalmColors.textInverse.withValues(alpha: .72),
  );

  /// 사진 높이와 그래프 반지름을 본문 높이에 맞춘다.
  static ({double photo, double radius}) _fit(
    BuildContext context,
    BoxConstraints box, {
    required String explanation,
    required bool hasScores,
    required bool canSend,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    final text = TextPainter(
      text: TextSpan(text: explanation, style: _explanationStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: math.max(0, box.maxWidth - 40));
    // 사진 아래 여백 20 + 설명 + 맨 아래 24, 보낼 수 없을 때의 안내 두 줄.
    final below =
        20 +
        text.height +
        24 +
        (canSend
            ? 0
            : 24 + scaler.scale(15) * 1.5 + 4 + scaler.scale(13) * 1.5);
    text.dispose();
    final height = box.maxHeight;
    if (!height.isFinite) return (photo: 360, radius: 80);
    final ideal = math.max(height * .56, 260.0);
    if (!hasScores) {
      return (photo: math.max(height - below, 260.0), radius: 80);
    }
    double radar(double r) => MatchSimilarityRadar.heightFor(context, r) + 16;
    final room = height - below - ideal;
    final unit = radar(1) - radar(0);
    final radius = ((room - radar(0)) / unit).clamp(60.0, 80.0);
    final photo = math.max(height - below - radar(radius), 240.0);
    return (photo: math.min(photo, height * .62), radius: radius);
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
            Text(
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
