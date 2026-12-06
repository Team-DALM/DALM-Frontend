import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_button.dart';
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
      child: Dialog(
        backgroundColor: DalmColors.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: SizedBox(
                  width: 76,
                  child: DalmPhotoFrame(
                    image: AuthenticatedNetworkImageProvider(
                      widget.moment.imageUrl,
                    ),
                    semanticLabel: '삭제할 사진',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '이 장면의 탐색을\n중단할까요?',
                textAlign: TextAlign.center,
                style: DalmTypography.serifHeadline,
              ),
              const SizedBox(height: 14),
              Text(
                '삭제한 사진으로는 더 이상 닮은 장면을 찾지 않아요.',
                textAlign: TextAlign.center,
                style: DalmTypography.caption.copyWith(
                  fontSize: 10,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: DalmColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DeletionEffect(label: '사진이 나의 순간들에서 삭제돼요'),
                    SizedBox(height: 12),
                    _DeletionEffect(label: '이 사진의 탐색을 중단해요'),
                    SizedBox(height: 12),
                    _DeletionEffect(label: '이 장면으로 더 이상 매칭하지 않아요'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '삭제한 사진은 앱에서 되돌릴 수 없어요.',
                textAlign: TextAlign.center,
                style: DalmTypography.caption.copyWith(
                  fontSize: 10,
                  color: DalmColors.destructive,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.destructive,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              DalmButton(
                label: '탐색 중단하고 삭제',
                variant: DalmButtonVariant.destructive,
                isLoading: _isDeleting,
                onPressed: _delete,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isDeleting
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(
                  '계속 탐색하기',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeletionEffect extends StatelessWidget {
  const _DeletionEffect({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 4),
        child: Icon(Icons.circle, size: 5, color: DalmColors.destructive),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          label,
          style: DalmTypography.caption.copyWith(fontSize: 10),
        ),
      ),
    ],
  );
}
