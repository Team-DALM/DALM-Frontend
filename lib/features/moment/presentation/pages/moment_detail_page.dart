import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_management.dart';
import '../widgets/moment_management_sheet.dart';
import '../widgets/moment_delete_dialog.dart';
import 'moment_deleted_page.dart';
import '../../domain/entities/moment_summary.dart';
import '../view_models/moment_detail_view_model.dart';
import '../widgets/moment_search_information.dart';
import '../widgets/moment_photo_date_badge.dart';
import '../widgets/moment_expired_detail_content.dart';

class MomentDetailPage extends ConsumerWidget {
  const MomentDetailPage({super.key, required this.photoId, this.onDeleted});

  final String photoId;
  final ValueChanged<MomentDeletionResult>? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = momentDetailViewModelProvider(photoId);
    final detail = ref.watch(provider);
    final isExpired = detail.value?.status == MomentStatus.expired;
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: 'DALM',
        showBackButton: true,
        actionLabel: isExpired ? '탐색 상세' : null,
        onActionPressed: isExpired
            ? () => _showInformation(context, detail.value!)
            : null,
        onMorePressed: isExpired || detail.value == null
            ? null
            : () {
                final moment = detail.value!;
                if (moment.status == MomentStatus.searching) {
                  _showManagement(context, moment);
                } else {
                  _showInformation(context, moment);
                }
              },
      ),
      body: SafeArea(
        top: false,
        child: detail.when(
          loading: () =>
              const DalmLoadingSkeleton(DalmLoadingLayout.momentDetail),
          error: (error, stackTrace) => _DetailMessage(
            message: '순간을 불러오지 못했어요.',
            onRetry: () => ref.invalidate(provider),
          ),
          data: (moment) => moment == null
              ? const _DetailMessage(message: '이 순간을 찾을 수 없어요.')
              : moment.status == MomentStatus.expired
              ? MomentExpiredDetailContent(moment: moment)
              : _MomentDetailContent(moment: moment),
        ),
      ),
    );
  }

  Future<void> _showManagement(
    BuildContext context,
    MomentSummary moment,
  ) async {
    final action = await showModalBottomSheet<MomentManagementAction>(
      context: context,
      backgroundColor: DalmColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      showDragHandle: false,
      isScrollControlled: true,
      builder: (_) => const MomentManagementSheet(),
    );
    if (!context.mounted || action != MomentManagementAction.delete) return;
    final result = await showDialog<MomentDeletionResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MomentDeleteDialog(moment: moment),
    );
    if (!context.mounted || result == null) return;
    if (onDeleted != null) {
      onDeleted!(result);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => MomentDeletedPage(
            result: result,
            onReturnToMoments: () => Navigator.of(context).maybePop(),
            onNavigationTap: (_) => Navigator.of(context).maybePop(),
          ),
        ),
      );
    }
  }

  void _showInformation(BuildContext context, MomentSummary moment) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DalmColors.background,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('탐색 안내', style: DalmTypography.title),
              const SizedBox(height: 16),
              MomentSearchInformation(
                isExpired: moment.status == MomentStatus.expired,
                isMatched: moment.status == MomentStatus.matched,
              ),
              const SizedBox(height: 20),
              DalmButton(
                label: '닫기',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MomentDetailContent extends StatelessWidget {
  const _MomentDetailContent({required this.moment});

  final MomentSummary moment;

  @override
  Widget build(BuildContext context) {
    final isSearching = moment.status == MomentStatus.searching;
    final isMatched = moment.status == MomentStatus.matched;
    final currentDay = (7 - (moment.remainingDays ?? 0) + 1).clamp(1, 7);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: DalmPhotoFrame(
              image: AuthenticatedNetworkImageProvider(moment.imageUrl),
              semanticLabel: moment.aiTitle ?? '내가 남긴 사진',
              overlay: MomentPhotoDateBadge(date: moment.registeredAt),
            ),
          ),
          const SizedBox(height: 36),
          Text(
            isSearching
                ? 'SEARCHING · DAY ${currentDay.toString().padLeft(2, '0')}'
                : isMatched
                ? 'MATCHED'
                : 'EXPIRED · 7 DAYS',
            style: DalmTypography.caption.copyWith(
              color: DalmColors.secondaryAction,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isSearching ? _searchingHeadline() : moment.aiTitle ?? '기억에 남겨둔 순간',
            style: DalmTypography.serifHeadline.copyWith(
              color: DalmColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          if (isSearching) ...[
            Semantics(
              label: '7일 탐색 중 $currentDay일 차',
              child: DalmProgressIndicator.daily(currentDay: currentDay),
            ),
            const SizedBox(height: 24),
          ] else ...[
            Text(
              isMatched
                  ? '당신이 남긴 사진이 닮은 장면과 이어졌어요.'
                  : '연결되지 않은 사진도 당신의 하루로 계속 남아 있어요.',
              style: DalmTypography.body.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
          ],
          MomentSearchInformation(
            isExpired: moment.status == MomentStatus.expired,
            isMatched: isMatched,
          ),
        ],
      ),
    );
  }

  String _searchingHeadline() {
    final title = moment.aiTitle?.trim();
    if (title == null || title.isEmpty) return '당신이 남긴 순간과\n닮은 장면을 찾고 있어요.';
    if (title.endsWith('요.') || title.endsWith('요')) return title;
    final last = title.runes.last;
    final hasFinalConsonant =
        last >= 0xAC00 && last <= 0xD7A3 && (last - 0xAC00) % 28 != 0;
    return '$title${hasFinalConsonant ? '을' : '를'}\n닮은 장면을 찾고 있어요.';
  }
}

class _DetailMessage extends StatelessWidget {
  const _DetailMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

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
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              DalmButton(label: '다시 시도', onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
