import 'package:dalm/core/widgets/dalm_dialog.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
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
  String? _error;

  Future<void> _setNotifications(bool enabled) async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await ref
          .read(searchNotificationSettingsProvider.notifier)
          .setEnabled(enabled);
    } catch (_) {
      if (mounted) setState(() => _error = '알림 설정을 저장하지 못했어요. 다시 시도해주세요.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(searchNotificationSettingsProvider);
    return DalmSheetFrame(
      title: '탐색 중인 사진 관리',
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1, color: DalmColors.border),
        settings.when(
          loading: () => Semantics(
            label: '알림 설정을 불러오는 중',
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
                    '알림 설정을 불러오지 못했어요.',
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(searchNotificationSettingsProvider),
                  child: const Text('다시 시도'),
                ),
              ],
            ),
          ),
          data: (value) => DalmSheetRow(
            title: '탐색 결과 알림',
            description: value.isMixed
                ? '현재 두 알림 설정이 달라요. 켜면 둘 다 받아요.'
                : '모든 순간의 매칭·7일 탐색 종료 알림에 적용돼요.',
            trailing: Switch.adaptive(
              value: value.enabled,
              activeTrackColor: DalmColors.secondaryAction,
              onChanged: _isSaving ? null : _setNotifications,
            ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.destructive,
              ),
            ),
          ),
        DalmSheetRow(
          title: '탐색 중단 및 사진 삭제',
          description: '사진을 삭제하고 이 장면의 탐색을 중단해요.',
          titleColor: DalmColors.destructive,
          onTap: _isSaving
              ? null
              : () => Navigator.of(context).pop(MomentManagementAction.delete),
        ),
        const SizedBox(height: 12),
        Text(
          '매칭된 이후에는 이 메뉴에서 사진을 삭제할 수 없어요.',
          style: DalmTypography.caption.copyWith(
            height: 1.45,
            color: DalmColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        DalmDialogButton(
          label: '취소',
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
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: DalmColors.border)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: child,
    ),
  );
}
