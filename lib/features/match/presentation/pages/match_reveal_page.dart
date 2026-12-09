import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_overlapping_photos.dart';
import '../../../home/presentation/view_models/home_view_model.dart';
import '../../data/providers/match_data_providers.dart';
import '../view_models/match_detail_view_model.dart';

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
      if (mounted) ref.invalidate(homeViewModelProvider);
    } catch (_) {
      // 확인 기록에 실패해도 이미 불러온 상세는 열 수 있다.
    }
    if (mounted) widget.onOpen();
  }

  @override
  Widget build(BuildContext context) {
    final provider = matchDetailViewModelProvider(widget.matchId);
    final detail = ref.watch(provider);
    return Scaffold(
      backgroundColor: DalmColors.primaryAction,
      appBar: AppBar(
        backgroundColor: DalmColors.primaryAction,
        foregroundColor: DalmColors.textInverse,
        title: const Text('DALM', style: DalmTypography.title),
      ),
      body: SafeArea(
        top: false,
        child: detail.when(
          loading: () =>
              const DalmLoadingSkeleton(DalmLoadingLayout.matchReveal),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text(
                '다시 시도',
                style: TextStyle(color: DalmColors.textInverse),
              ),
            ),
          ),
          data: (match) {
            if (match == null) {
              return const Center(
                child: Text(
                  '매칭을 찾지 못했어요.',
                  style: TextStyle(color: DalmColors.textInverse),
                ),
              );
            }
            return DalmFixedActions(
              body: ListView(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 32),
                children: [
                  Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth
                            .clamp(1.0, 360.0)
                            .toDouble();
                        final photoWidth = width * 0.65;
                        return DalmOverlappingPhotos(
                          firstImage: AuthenticatedNetworkImageProvider(
                            match.myImageUrl,
                          ),
                          secondImage: AuthenticatedNetworkImageProvider(
                            match.partnerImageUrl,
                          ),
                          firstLabel: '나의 장면',
                          secondLabel: '낯선 이의 장면',
                          photoWidth: photoWidth,
                          photoHeight: photoWidth * 1.25,
                          horizontalOffset: width - photoWidth,
                          verticalOffset: photoWidth * 0.42,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    '하루에 닮은 순간을 찾았어요.',
                    style: DalmTypography.serifHeadline.copyWith(
                      color: DalmColors.textInverse,
                    ),
                  ),
                ],
              ),
              actions: [
                DalmButton(
                  label: '두 장면이 닮은 이유 보기',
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
