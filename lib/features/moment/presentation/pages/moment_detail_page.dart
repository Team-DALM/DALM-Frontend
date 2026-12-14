import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_sheet.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_management.dart';
import '../widgets/moment_management_sheet.dart';
import '../widgets/moment_delete_dialog.dart';
import 'moment_deleted_page.dart';
import '../../domain/entities/moment_summary.dart';
import '../view_models/moment_detail_view_model.dart';
import '../widgets/moment_detail_content.dart';

import 'package:dalm/core/widgets/dalm_entrance.dart';

class MomentDetailPage extends ConsumerWidget {
  const MomentDetailPage({super.key, required this.photoId, this.onDeleted});

  final String photoId;
  final ValueChanged<MomentDeletionResult>? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = momentDetailViewModelProvider(photoId);
    final detail = ref.watch(provider);
    final moment = detail.value;
    // 시안 D: 먹색 바탕에 사진이 맨 위까지 올라오고, 앱 바는 그 위에 흰 글씨로 얹는다.
    return Scaffold(
      backgroundColor: DalmColors.primaryAction,
      extendBodyBehindAppBar: true,
      appBar: DalmAppBar(
        title: '나의 순간',
        showBackButton: true,
        onDark: true,
        onMorePressed: moment != null && moment.status == MomentStatus.searching
            ? () => _showManagement(context, moment)
            : null,
      ),
      body: SafeArea(
        top: false,
        child: DalmEntrance(
          // 로딩이 끝나 내용이 뜰 때 한 번 더 떠오르게 한다.
          key: ValueKey(detail.hasValue),
          child: detail.when(
            loading: () => Padding(
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + kToolbarHeight,
              ),
              child: const DalmLoadingSkeleton(DalmLoadingLayout.momentDetail),
            ),
            error: (error, stackTrace) => _DetailMessage(
              message: '순간을 불러오지 못했어요.',
              onRetry: () => ref.invalidate(provider),
            ),
            data: (moment) => moment == null
                ? const _DetailMessage(message: '이 순간을 찾을 수 없어요.')
                : MomentDetailContent(moment: moment),
          ),
        ),
      ),
    );
  }

  Future<void> _showManagement(
    BuildContext context,
    MomentSummary moment,
  ) async {
    final action = await showDalmSheet<MomentManagementAction>(
      context,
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
          ),
        ),
      );
    }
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
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textInverse,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              DalmButton(
                label: '다시 시도',
                variant: DalmButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
