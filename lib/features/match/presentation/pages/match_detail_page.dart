import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_photo_pair.dart';
import '../../domain/entities/match_detail.dart';
import '../view_models/match_detail_view_model.dart';
import '../widgets/match_postcard_action.dart';

class MatchDetailPage extends ConsumerWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    required this.onSearchingDetail,
    required this.onPostcardWrite,
  });

  final String matchId;
  final ValueChanged<String> onSearchingDetail;
  final VoidCallback onPostcardWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = matchDetailViewModelProvider(matchId);
    final state = ref.watch(provider);
    final detail = state.value;
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: 'DALM',
        showBackButton: true,
        actionLabel: detail == null ? null : '탐색 상세',
        onActionPressed: detail == null
            ? null
            : () => onSearchingDetail(detail.myPhotoId),
      ),
      body: SafeArea(
        top: false,
        child: state.when(
          loading: () =>
              const DalmLoadingSkeleton(DalmLoadingLayout.matchDetail),
          error: (error, stackTrace) => _ErrorContent(
            message: '닮은 순간을 불러오지 못했어요.',
            onRetry: () => ref.invalidate(provider),
          ),
          data: (detail) => detail == null
              ? _ErrorContent(
                  message: '매칭 상세 정보를 아직 확인할 수 없어요.',
                  onRetry: () => ref.invalidate(provider),
                )
              : _MatchDetailContent(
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
                ),
        ),
      ),
    );
  }
}

class _MatchDetailContent extends StatelessWidget {
  const _MatchDetailContent({
    required this.detail,
    this.onReportUser,
    required this.onPostcardWrite,
  });
  final MatchDetail detail;
  final VoidCallback? onReportUser;
  final VoidCallback onPostcardWrite;

  @override
  Widget build(BuildContext context) {
    final metadata = _metadata();
    return DalmFixedActions(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (metadata.isNotEmpty) ...[
              Text(
                metadata,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.destructive,
                ),
              ),
              const SizedBox(height: 14),
            ],
            const Text(
              '서로 다른 곳에서,\n비슷한 순간을 보았어요',
              style: DalmTypography.serifHeadline,
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              decoration: BoxDecoration(
                color: DalmColors.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  DalmPhotoPair(
                    leftImage: AuthenticatedNetworkImageProvider(
                      detail.myImageUrl,
                    ),
                    rightImage: AuthenticatedNetworkImageProvider(
                      detail.partnerImageUrl,
                    ),
                    status: DalmPhotoPairStatus.revealed,
                    imageAspectRatio: 2 / 3,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '나의 장면',
                          textAlign: TextAlign.center,
                          style: DalmTypography.caption.copyWith(
                            color: DalmColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '낯선 이의 장면',
                          textAlign: TextAlign.center,
                          style: DalmTypography.caption.copyWith(
                            color: DalmColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text('두 장면이 닮은 이유', style: DalmTypography.bodyBold),
            const SizedBox(height: 20),
            Text(
              detail.explanation.trim().isEmpty
                  ? '매칭 이유를 아직 확인할 수 없어요.'
                  : detail.explanation,
              style: DalmTypography.body.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            for (final (key, label, color) in const [
              ('scene', '장면', DalmColors.success),
              ('object_action', '사물', DalmColors.secondaryAction),
              ('composition', '구도', DalmColors.textPrimary),
              ('color', '색감', DalmColors.destructive),
              ('mood', '분위기', DalmColors.emotionalAccent),
            ])
              if (detail.similarityScores[key] case final double score)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 54,
                        child: Text(label, style: DalmTypography.caption),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: score,
                          semanticsLabel: label,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(4),
                          backgroundColor: DalmColors.border,
                          color: color,
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${(score * 100).round()}%',
                          textAlign: TextAlign.end,
                          style: DalmTypography.caption,
                        ),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 32),
            if (detail.postcardPermission != PostcardPermission.canSend)
              MatchPostcardAction(
                permission: detail.postcardPermission,
                onWrite: onPostcardWrite,
              ),
            if (onReportUser != null)
              TextButton(onPressed: onReportUser, child: const Text('사용자 신고')),
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
      actions: detail.postcardPermission != PostcardPermission.canSend
          ? const []
          : [
              MatchPostcardAction(
                permission: detail.postcardPermission,
                onWrite: onPostcardWrite,
              ),
            ],
    );
  }

  String _metadata() {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final date = (detail.matchedAt ?? detail.myPhoto.registeredAt).toLocal();
    return 'MATCHED · ${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}';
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: DalmTypography.bodyBold,
            ),
            const SizedBox(height: 16),
            DalmButton(label: '다시 시도', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
