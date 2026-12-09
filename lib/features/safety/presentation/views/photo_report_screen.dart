import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/features/match/presentation/view_models/match_evaluation_view_model.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/view_models/photo_report_view_model.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_description_field.dart';
import 'package:dalm/features/safety/presentation/widgets/report_reason_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PhotoReportReason {
  offensivePostcard('불쾌하거나 부적절한 엽서', 'OFFENSIVE_POSTCARD'),
  inappropriate('불쾌하거나 부적절한 사진', 'INAPPROPRIATE_PHOTO'),
  sexualOrViolent('선정적이거나 폭력적인 내용', 'SEXUAL_OR_VIOLENT'),
  hateOrDiscrimination('혐오 또는 차별적 내용', 'HATE_OR_DISCRIMINATION'),
  personalInformation('개인정보 노출', 'PERSONAL_INFORMATION'),
  advertisement('광고 또는 외부 연락처 유도', 'ADVERTISEMENT'),
  other('기타', 'OTHER');

  const PhotoReportReason(this.label, this.code);
  final String label;
  final String code;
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
        ),
        isSubmitting: submitState.isSubmitting,
      );
    } else {
      final provider = matchEvaluationViewModelProvider(matchId);
      content = ref
          .watch(provider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => _PhotoReportLoadFailure(
              message: error.toString().replaceFirst('NetworkException: ', ''),
              onRetry: () => ref.invalidate(provider),
            ),
            data: (detail) => _buildReportContent(
              targetId: detail.partnerPhoto.id,
              partnerUserId: detail.partner?.id,
              summary: _ReportedPhotoSummary(
                image: AuthenticatedNetworkImageProvider(
                  detail.partnerPhoto.imageUrl,
                ),
                travelerName: detail.partner?.nickname ?? '익명 사용자',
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
          title: '${widget.targetType.label} 신고',
          showBackButton: true,
          leadingWidth: 44,
          dividerIndent: 20,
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
    return DalmFixedActions(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            summary,
            if (widget.targetType == ReportTargetType.user) ...[
              const SizedBox(height: 12),
              const Text('신고가 접수되면 상대도 함께 차단돼요.', style: DalmTypography.body),
            ],
            const SizedBox(height: 22),
            const Divider(height: 1, color: DalmColors.border),
            const SizedBox(height: 15),
            Text(
              '어떤 문제가 있었나요?',
              style: DalmTypography.serifHeadline.copyWith(
                color: DalmColors.textInk,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '가장 가까운 사유 하나를 선택해주세요.',
              style: DalmTypography.caption.copyWith(
                fontSize: 9,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 23),
            ..._reasons.map(
              (reason) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ReportReasonTile(
                  label: reason.label,
                  isSelected: _selectedReason == reason,
                  onTap: () => setState(() => _selectedReason = reason),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ReportDescriptionField(controller: _descriptionController),
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
      actions: [
        DalmButton(
          label: '신고 접수하기',
          variant: DalmButtonVariant.destructive,
          onPressed: _selectedReason == null
              ? null
              : () => _submit(targetId, partnerUserId),
          isLoading: isSubmitting,
          fontSize: 13,
        ),
        const SizedBox(height: 18),
        Text(
          '허위 신고가 반복되면 서비스 이용이 제한될 수 있어요.',
          textAlign: TextAlign.center,
          style: DalmTypography.caption.copyWith(
            fontSize: 8,
            color: DalmColors.textDisabled,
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
            const Icon(
              Icons.error_outline_rounded,
              size: 32,
              color: DalmColors.textDisabled,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: DalmTypography.body.copyWith(
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              child: DalmButton(label: '다시 시도', onPressed: onRetry),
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
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: DalmPhotoFrame(
            image: image,
            aspectRatio: 4 / 5,
            semanticLabel: '신고 대상 사진',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$travelerName 의 사진',
                style: DalmTypography.bodyBold.copyWith(
                  fontSize: 12,
                  color: DalmColors.textInk,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '신고하면 검토가 끝날 때까지 숨겨져요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '상대에게 신고자 정보는 공개되지 않아요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.secondaryAction,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
