import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_dialog.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/moment_management.dart';
import '../../domain/entities/moment_summary.dart';
import '../view_models/moment_management_view_model.dart';

import 'package:dalm/core/widgets/dalm_word_text.dart';

class MomentDeleteDialog extends ConsumerStatefulWidget {
  const MomentDeleteDialog({super.key, required this.moment});
  final MomentSummary moment;
  @override
  ConsumerState<MomentDeleteDialog> createState() => _MomentDeleteDialogState();
}

class _MomentDeleteDialogState extends ConsumerState<MomentDeleteDialog> {
  bool _isDeleting = false;
  bool _failed = false;

  Future<void> _delete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _failed = false;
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
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_isDeleting,
      child: DalmDialogFrame(
        leading: SizedBox(
          width: 52,
          child: DalmPhotoFrame(
            image: AuthenticatedNetworkImageProvider(
              widget.moment.imageUrl,
              size: DalmImageSize.thumb,
            ),
            borderRadius: BorderRadius.circular(8),
            semanticLabel: l10n.momentDeletePhotoSemantics,
          ),
        ),
        title: l10n.momentDeleteDialogTitle,
        message: l10n.momentDeleteDialogMessage,
        actions: [
          DalmDialogButton(
            label: l10n.momentDeleteDialogConfirm,
            variant: DalmDialogButtonVariant.destructive,
            isLoading: _isDeleting,
            onPressed: _delete,
          ),
          DalmDialogButton(
            label: l10n.momentDeleteDialogKeep,
            variant: DalmDialogButtonVariant.secondary,
            onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
          ),
        ],
        children: [
          DalmDialogNotes([
            l10n.momentDeleteDialogNoteRemoved,
            l10n.momentDeleteDialogNoteSearchStops,
            l10n.momentDeleteDialogNoteNoMatch,
          ]),
          const SizedBox(height: 14),
          DalmWordText(
            l10n.momentDeleteDialogIrreversible,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.destructive,
            ),
          ),
          if (_failed) ...[
            const SizedBox(height: 8),
            DalmWordText(
              l10n.momentDeleteFailed,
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
