import 'dart:async';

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
import '../../../../core/widgets/dalm_overlapping_photos.dart';
import '../../../../core/widgets/dalm_word_text.dart';
import '../../../home/presentation/view_models/home_view_model.dart';
import '../../data/providers/match_data_providers.dart';
import '../view_models/match_detail_view_model.dart';

const _top = 24.0;
const _captionGap = 10.0;
const _textGap = 24.0;
const _bottom = 24.0;

double _textHeight(
  String text,
  TextStyle style,
  TextScaler textScaler,
  double maxWidth,
) {
  final painter = TextPainter(
    text: DalmWordText.span(text, style),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout(maxWidth: maxWidth);
  final height = painter.height;
  painter.dispose();
  return height;
}

class MatchRevealPage extends ConsumerStatefulWidget {
  const MatchRevealPage({
    super.key,
    required this.matchId,
    required this.onOpen,
  });

  final String matchId;
  final VoidCallback onOpen;

  @override
  ConsumerState<MatchRevealPage> createState() => _MatchRevealPageState();
}

class _MatchRevealPageState extends ConsumerState<MatchRevealPage> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await ref.read(markMatchViewedProvider)(widget.matchId);
      if (mounted && ref.exists(homeViewModelProvider)) {
        unawaited(
          ref.read(homeViewModelProvider.notifier).refreshAfterChange(),
        );
      }
    } catch (_) {
      // 확인 기록에 실패해도 이미 불러온 상세는 열 수 있다.
    }
    if (!mounted) return;
    // 뒤로 나가는 움직임 중에 응답이 오면 상세를 열지 않는다. 열면 아래의 홈이 바뀐다.
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      widget.onOpen();
    } else {
      setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = matchDetailViewModelProvider(widget.matchId);
    final detail = ref.watch(provider);
    final l10n = context.l10n;
    final headline = l10n.matchRevealHeadline;
    final myLabel = l10n.commonMyScene;
    final partnerLabel = l10n.commonStrangerScene;
    return Scaffold(
      backgroundColor: DalmColors.primaryAction,
      appBar: const DalmAppBar(
        title: '',
        showBackButton: true,
        onDark: true,
        backgroundColor: DalmColors.primaryAction,
      ),
      body: SafeArea(
        top: false,
        child: detail.when(
          loading: () =>
              const DalmLoadingSkeleton(DalmLoadingLayout.matchReveal),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(provider),
              child: Text(
                l10n.commonRetry,
                style: const TextStyle(color: DalmColors.textInverse),
              ),
            ),
          ),
          data: (match) {
            if (match == null) {
              return Center(
                child: Text(
                  l10n.matchNotFound,
                  style: const TextStyle(color: DalmColors.textInverse),
                ),
              );
            }
            return DalmFixedActions(
              body: LayoutBuilder(
                builder: (context, constraints) {
                  final contentWidth = (constraints.maxWidth - 40)
                      .clamp(1.0, double.infinity)
                      .toDouble();
                  final width = contentWidth.clamp(1.0, 420.0).toDouble();
                  final textScaler = MediaQuery.textScalerOf(context);
                  final headlineStyle = DalmTypography.serifHeadline.copyWith(
                    color: DalmColors.textInverse,
                  );
                  final captionStyle = DalmTypography.caption.copyWith(
                    color: DalmColors.textInverse,
                  );
                  // 글이 실제로 차지하는 높이만 빼고 남는 높이를 사진에 준다.
                  final headlineHeight = _textHeight(
                    headline,
                    headlineStyle,
                    textScaler,
                    contentWidth,
                  );
                  final captionHeight = _textHeight(
                    myLabel,
                    captionStyle,
                    textScaler,
                    width,
                  );
                  final photoArea =
                      constraints.maxHeight -
                      headlineHeight -
                      captionHeight -
                      _top -
                      _captionGap -
                      _textGap -
                      _bottom;
                  final photoWidth = (photoArea / 1.67)
                      .clamp(width * 0.5, width * 0.8)
                      .toDouble();
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      // 사진과 글을 한 묶음으로 아래에 붙이고 남는 높이는 위로 보낸다.
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: _top),
                          Center(
                            child: SizedBox(
                              width: width,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  DalmOverlappingPhotos(
                                    firstImage:
                                        AuthenticatedNetworkImageProvider(
                                          match.myImageUrl,
                                          size: DalmImageSize.medium,
                                        ),
                                    secondImage:
                                        AuthenticatedNetworkImageProvider(
                                          match.partnerImageUrl,
                                          size: DalmImageSize.medium,
                                        ),
                                    photoWidth: photoWidth,
                                    photoHeight: photoWidth * 1.25,
                                    horizontalOffset: width - photoWidth,
                                    verticalOffset: photoWidth * 0.42,
                                  ),
                                  const SizedBox(height: _captionGap),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(myLabel, style: captionStyle),
                                      Text(partnerLabel, style: captionStyle),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: _textGap),
                          DalmWordText(headline, style: headlineStyle),
                          const SizedBox(height: _bottom),
                        ],
                      ),
                    ),
                  );
                },
              ),
              actions: [
                DalmButton(
                  label: l10n.matchRevealOpen,
                  onPressed: _open,
                  isLoading: _opening,
                  variant: DalmButtonVariant.accent,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
