import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:dalm/core/widgets/dalm_switch.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_line.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../l10n/l10n.dart';
import '../view_models/moment_management_view_model.dart';

enum MomentManagementAction { delete }

class MomentManagementSheet extends ConsumerStatefulWidget {
  const MomentManagementSheet({super.key});
  @override
  ConsumerState<MomentManagementSheet> createState() =>
      _MomentManagementSheetState();
}

class _MomentManagementSheetState extends ConsumerState<MomentManagementSheet> {
  bool _isSaving = false;
  bool _saveFailed = false;

  Future<void> _setNotifications(bool enabled) async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
      _saveFailed = false;
    });
    try {
      await ref
          .read(searchNotificationSettingsProvider.notifier)
          .setEnabled(enabled);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(searchNotificationSettingsProvider);
    return DalmSheetFrame(
      title: l10n.momentManageSheetTitle,
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1),
        settings.when(
          loading: () => Semantics(
            label: l10n.momentManageNotificationLoading,
            child: const _Line(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DalmSkeletonBlock(95, 14),
                        SizedBox(height: 8),
                        DalmSkeletonBlock(155, 10),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  DalmSkeletonBlock(48, 28),
                ],
              ),
            ),
          ),
          error: (_, _) => _Line(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.momentManageNotificationLoadFailed,
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(searchNotificationSettingsProvider),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
          data: (value) => DalmSheetRow(
            title: l10n.momentManageNotificationTitle,
            description: value.isMixed
                ? l10n.momentManageNotificationMixed
                : l10n.momentManageNotificationDescription,
            trailing: DalmSwitch(
              value: value.enabled,
              onChanged: _isSaving ? null : _setNotifications,
            ),
          ),
        ),
        if (_saveFailed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DalmWordText(
              l10n.momentManageNotificationSaveFailed,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.destructive,
              ),
            ),
          ),
        DalmSheetRow(
          title: l10n.momentManageDeleteTitle,
          description: l10n.momentManageDeleteDescription,
          titleColor: DalmColors.destructive,
          onTap: _isSaving
              ? null
              : () => Navigator.of(context).pop(MomentManagementAction.delete),
        ),
        const SizedBox(height: 12),
        DalmWordText(
          l10n.momentManageDeleteNote,
          style: DalmTypography.caption.copyWith(
            height: 1.45,
            color: DalmColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        DalmDialogButton(
          label: l10n.commonCancel,
          variant: DalmDialogButtonVariant.secondary,
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// 불러오는 중·실패 때 쓰는, 아래 줄만 있는 줄.
class _Line extends StatelessWidget {
  const _Line({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(border: DalmLine.bottom),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: child,
    ),
  );
}
