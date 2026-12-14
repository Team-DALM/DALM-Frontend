import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_dialog.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../domain/entities/moment_management.dart';
import '../../domain/entities/moment_summary.dart';
import '../view_models/moment_management_view_model.dart';

class MomentDeleteDialog extends ConsumerStatefulWidget {
  const MomentDeleteDialog({super.key, required this.moment});
  final MomentSummary moment;
  @override
  ConsumerState<MomentDeleteDialog> createState() => _MomentDeleteDialogState();
}

class _MomentDeleteDialogState extends ConsumerState<MomentDeleteDialog> {
  bool _isDeleting = false;
  String? _error;

  Future<void> _delete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(momentManagementViewModelProvider)
          .deleteSearchingMoment(widget.moment);
      if (mounted) {
        Navigator.of(context).pop<MomentDeletionResult>(result);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isDeleting = false;
          _error = '삭제하지 못했어요. 다시 시도해주세요.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDeleting,
      child: DalmDialogFrame(
        leading: SizedBox(
          width: 52,
          child: DalmPhotoFrame(
            image: AuthenticatedNetworkImageProvider(widget.moment.imageUrl),
            borderRadius: BorderRadius.circular(8),
            semanticLabel: '삭제할 사진',
          ),
        ),
        title: '이 장면의 탐색을\n중단할까요?',
        message: '삭제한 사진으로는 더 이상 닮은 장면을 찾지 않아요.',
        actions: [
          DalmDialogButton(
            label: '탐색 중단하고 삭제',
            variant: DalmDialogButtonVariant.destructive,
            isLoading: _isDeleting,
            onPressed: _delete,
          ),
          DalmDialogButton(
            label: '계속 탐색하기',
            variant: DalmDialogButtonVariant.secondary,
            onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
          ),
        ],
        children: [
          const DalmDialogNotes([
            '사진이 나의 순간들에서 삭제돼요',
            '이 사진의 탐색을 중단해요',
            '이 장면으로 더 이상 매칭하지 않아요',
          ]),
          const SizedBox(height: 14),
          Text(
            '삭제한 사진은 앱에서 되돌릴 수 없어요.',
            style: DalmTypography.caption.copyWith(
              color: DalmColors.destructive,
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
        ],
      ),
    );
  }
}
