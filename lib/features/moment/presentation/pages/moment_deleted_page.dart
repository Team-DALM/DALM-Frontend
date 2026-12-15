import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_status_mark.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/moment_management.dart';

class MomentDeletedPage extends StatelessWidget {
  const MomentDeletedPage({
    super.key,
    required this.result,
    required this.onReturnToMoments,
  });
  final MomentDeletionResult result;
  final VoidCallback onReturnToMoments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nextRecord = switch (result.canRegisterToday) {
      true => l10n.momentDeletedNextRecordAvailable,
      false => l10n.momentDeletedNextRecordUnavailable,
      null => l10n.momentDeletedNextRecordCheckToday,
    };
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: result.wasTodayPhoto
            ? l10n.commonTodaysRecord
            : l10n.momentDeletedManageTitle,
        showBackButton: true,
        onBackPressed: onReturnToMoments,
      ),
      body: SafeArea(
        top: false,
        child: DalmFixedActions(
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: DalmStatusMark(icon: Icons.hide_image_outlined),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.momentDeletedHeadline,
                  textAlign: TextAlign.center,
                  style: DalmTypography.serifHeadline,
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.momentDeletedBody,
                  textAlign: TextAlign.center,
                  style: DalmTypography.body.copyWith(
                    fontSize: 15,
                    height: 1.6,
                    color: DalmColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 36),
                // 무엇이 바뀌었는지는 아이콘 없이 선으로 나눈 줄로만 적는다.
                const Divider(height: 1, color: DalmColors.border),
                _SummaryRow(
                  label: result.wasTodayPhoto
                      ? l10n.commonTodaysPhoto
                      : l10n.momentDeletedSelectedPhoto,
                  value: l10n.momentDeletedStatusDeleted,
                  color: DalmColors.statusErrorForeground,
                ),
                const Divider(height: 1, color: DalmColors.border),
                _SummaryRow(
                  label: l10n.momentDeletedSearchLabel,
                  value: l10n.momentDeletedStatusStopped,
                  color: DalmColors.textPrimary,
                ),
                const Divider(height: 1, color: DalmColors.border),
                _SummaryRow(
                  label: l10n.momentDeletedNextRecordLabel,
                  value: nextRecord,
                  color: DalmColors.textPrimary,
                ),
                const Divider(height: 1, color: DalmColors.border),
              ],
            ),
          ),
          actions: [
            DalmButton(
              label: l10n.commonBackToMoments,
              onPressed: onReturnToMoments,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: DalmTypography.body.copyWith(
              fontSize: 14,
              color: DalmColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: DalmTypography.body.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}
