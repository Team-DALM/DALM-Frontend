import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/core/widgets/dalm_spinner.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/match/presentation/routes/match_management.dart';
import 'package:dalm/features/match/presentation/view_models/match_evaluation_view_model.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/view_models/photo_report_view_model.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_description_field.dart';
import 'package:dalm/features/safety/presentation/widgets/report_reason_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PhotoReportReason {
  offensivePostcard('OFFENSIVE_POSTCARD'),
  inappropriate('INAPPROPRIATE_PHOTO'),
  sexualOrViolent('SEXUAL_OR_VIOLENT'),
  hateOrDiscrimination('HATE_OR_DISCRIMINATION'),
  personalInformation('PERSONAL_INFORMATION'),
  advertisement('ADVERTISEMENT'),
  other('OTHER');

  const PhotoReportReason(this.code);
  final String code;

  String label(AppLocalizations l10n) => switch (this) {
    PhotoReportReason.offensivePostcard =>
      l10n.safetyReportReasonOffensivePostcard,
    PhotoReportReason.inappropriate =>
      l10n.safetyReportReasonInappropriatePhoto,
    PhotoReportReason.sexualOrViolent => l10n.safetyReportReasonSexualOrViolent,
    PhotoReportReason.hateOrDiscrimination =>
      l10n.safetyReportReasonHateOrDiscrimination,
    PhotoReportReason.personalInformation =>
      l10n.safetyReportReasonPersonalInformation,
    PhotoReportReason.advertisement => l10n.safetyReportReasonAdvertisement,
    PhotoReportReason.other => l10n.safetyReportReasonOther,
  };
}

typedef PhotoReportSubmitted = void Function(
  Report report,
  String? partnerUserId,
);

class PhotoReportScreen extends ConsumerStatefulWidget {
  const PhotoReportScreen({super.key, required this.matchId, this.onSubmit})
    : targetType = ReportTargetType.photo,
      targetId = null,
      targetPreview = null;

  const PhotoReportScreen.forTarget({
    super.key,
    required this.targetType,
    required String this.targetId,
    required String this.targetPreview,
  }) : matchId = null,
       onSubmit = null;

  final String? matchId;
  final ReportTargetType targetType;
  final String? targetId;
  final String? targetPreview;
  final PhotoReportSubmitted? onSubmit;

  @override
  ConsumerState<PhotoReportScreen> createState() => _PhotoReportScreenState();
}

class _PhotoReportScreenState extends ConsumerState<PhotoReportScreen> {
  final _descriptionController = TextEditingController();
  late PhotoReportReason? _selectedReason = switch (widget.targetType) {
    ReportTargetType.photo => PhotoReportReason.inappropriate,
    ReportTargetType.postcard || ReportTargetType.user => null,
  };

  Iterable<PhotoReportReason> get _reasons => PhotoReportReason.values.where(
    (reason) => switch (reason) {
      PhotoReportReason.inappropriate =>
        widget.targetType == ReportTargetType.photo,
      PhotoReportReason.offensivePostcard =>
        widget.targetType == ReportTargetType.postcard,
      _ => true,
    },
  );

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit(String targetId, String? partnerUserId) async {
    final reason = _selectedReason;
    if (reason == null) return;

    final report = await ref
        .read(photoReportViewModelProvider.notifier)
        .submit(
          targetId: targetId,
          targetType: widget.targetType,
          reasonCode: reason.code,
          detail: _descriptionController.text,
        );

    if (!mounted) return;

    if (report != null) {
      ref.invalidate(reportHistoryProvider);
      // 서버는 신고한 사진의 매칭을 내 목록에서 바로 숨긴다.
      if (widget.targetType == ReportTargetType.photo) {
        refreshMatchedLists(ref.invalidate);
      }
      if (widget.targetId != null) {
        Navigator.of(context).pop(report);
      } else {
        widget.onSubmit?.call(report, partnerUserId);
      }
      return;
    }

    final errorMessage = ref.read(photoReportViewModelProvider).errorMessage;
    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final submitState = ref.watch(photoReportViewModelProvider);
    final matchId = widget.matchId;
    final Widget content;
    if (matchId == null) {
      content = _buildReportContent(
        targetId: widget.targetId!,
        partnerUserId: null,
        summary: Text(
          widget.targetPreview!,
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
          style: DalmTypography.body.copyWith(
            fontSize: 15,
            height: 1.5,
            color: DalmColors.textPrimary,
          ),
        ),
        isSubmitting: submitState.isSubmitting,
      );
    } else {
      final provider = matchEvaluationViewModelProvider(matchId);
      content = ref
          .watch(provider)
          .when(
            loading: () => const Center(child: DalmSpinner(size: 24)),
            error: (error, stackTrace) => _PhotoReportLoadFailure(
              message: error is NetworkException
                  ? error.message
                  : l10n.matchEvaluationLoadFailed,
              onRetry: () => ref.invalidate(provider),
            ),
            data: (detail) => _buildReportContent(
              targetId: detail.partnerPhoto.id,
              partnerUserId: detail.partner?.id,
              summary: _ReportedPhotoSummary(
                image: AuthenticatedNetworkImageProvider(
                  detail.partnerPhoto.imageUrl,
                  size: DalmImageSize.thumb,
                ),
                travelerName:
                    detail.partner?.nickname ?? l10n.safetyAnonymousUser,
              ),
              isSubmitting: submitState.isSubmitting,
            ),
          );
    }

    return PopScope(
      canPop: !submitState.isSubmitting,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        appBar: DalmAppBar(
          title: switch (widget.targetType) {
            ReportTargetType.photo => l10n.safetyReportTitlePhoto,
            ReportTargetType.postcard => l10n.safetyReportTitlePostcard,
            ReportTargetType.user => l10n.safetyReportTitleUser,
          },
          showBackButton: true,
        ),
        body: SafeArea(top: false, child: content),
      ),
    );
  }

  Widget _buildReportContent({
    required String targetId,
    required String? partnerUserId,
    required Widget summary,
    required bool isSubmitting,
  }) {
    final l10n = context.l10n;
    return DalmFixedActions(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            summary,
            if (widget.targetType == ReportTargetType.user) ...[
              const SizedBox(height: 8),
              DalmWordText(
                l10n.commonReportAlsoBlocks,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 28),
            Text(
              l10n.safetyReportQuestion,
              style: DalmTypography.title.copyWith(
                fontSize: 18,
                height: 1.35,
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            DalmWordText(
              l10n.safetyReportQuestionHint,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ..._reasons.map(
              (reason) => ReportReasonTile(
                label: reason.label(l10n),
                isSelected: _selectedReason == reason,
                onTap: () => setState(() => _selectedReason = reason),
              ),
            ),
            ReportDescriptionField(controller: _descriptionController),
          ],
        ),
      ),
      actions: [
        DalmButton(
          label: l10n.safetyReportSubmit,
          variant: DalmButtonVariant.destructive,
          onPressed: _selectedReason == null
              ? null
              : () => _submit(targetId, partnerUserId),
          isLoading: isSubmitting,
        ),
        const SizedBox(height: 12),
        DalmWordText(
          l10n.safetyReportFalseWarning,
          textAlign: TextAlign.center,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PhotoReportLoadFailure extends StatelessWidget {
  const _PhotoReportLoadFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DalmWordText(
              message,
              textAlign: TextAlign.center,
              style: DalmTypography.body.copyWith(
                fontSize: 15,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              child: DalmButton(
                label: context.l10n.commonRetry,
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportedPhotoSummary extends StatelessWidget {
  const _ReportedPhotoSummary({
    required this.image,
    required this.travelerName,
  });

  final ImageProvider image;
  final String travelerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: DalmPhotoFrame(
            image: image,
            aspectRatio: 4 / 5,
            borderRadius: BorderRadius.circular(8),
            semanticLabel: l10n.safetyReportPhotoSemantic,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.safetyReportPhotoOwner(travelerName),
                style: DalmTypography.body.copyWith(
                  fontSize: 15,
                  color: DalmColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              DalmWordText(
                l10n.safetyReportHiddenUntilReviewed,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 2),
              DalmWordText(
                l10n.safetyReportReporterPrivate,
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.secondaryAction,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
