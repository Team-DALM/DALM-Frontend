import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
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
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 4,
                decoration: BoxDecoration(
                  color: DalmColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('탐색 중인 사진 관리', style: DalmTypography.bodyBold),
            const SizedBox(height: 20),
            _ManagementCard(
              child: settings.when(
                loading: () => Semantics(
                  label: '알림 설정을 불러오는 중',
                  child: const Row(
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
                error: (_, _) => Column(
                  children: [
                    const Text(
                      '알림 설정을 불러오지 못했어요.',
                      style: DalmTypography.caption,
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(searchNotificationSettingsProvider),
                      child: const Text('다시 시도'),
                    ),
                  ],
                ),
                data: (value) => Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '탐색 결과 알림',
                            style: DalmTypography.bodyBold,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            value.isMixed
                                ? '현재 두 알림 설정이 달라요. 켜면 둘 다 받아요.'
                                : '모든 순간의 매칭·7일 탐색 종료 알림에 적용돼요.',
                            style: DalmTypography.caption.copyWith(
                              fontSize: 10,
                              color: DalmColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch.adaptive(
                      value: value.enabled,
                      activeTrackColor: DalmColors.secondaryAction,
                      onChanged: _isSaving ? null : _setNotifications,
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.destructive,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Material(
              color: DalmColors.background,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _isSaving
                    ? null
                    : () =>
                          Navigator.of(context)
                              .pop(MomentManagementAction.delete),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '탐색 중단 및 사진 삭제',
                              style: DalmTypography.bodyBold.copyWith(
                                color: DalmColors.destructive,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '사진을 삭제하고 이 장면의 탐색을 중단해요.',
                              style: DalmTypography.caption.copyWith(
                                fontSize: 10,
                                color: DalmColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: DalmColors.destructive,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              child: Text(
                '취소',
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '매칭된 이후에는 이 메뉴에서 사진을 삭제할 수 없어요.',
              textAlign: TextAlign.center,
              style: DalmTypography.caption.copyWith(
                fontSize: 10,
                color: DalmColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagementCard extends StatelessWidget {
  const _ManagementCard({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: DalmColors.background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );
}
