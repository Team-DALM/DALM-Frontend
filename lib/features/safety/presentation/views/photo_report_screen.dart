import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/features/match/presentation/view_models/match_evaluation_view_model.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/view_models/photo_report_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/report_description_field.dart';
import 'package:dalm/features/safety/presentation/widgets/report_reason_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PhotoReportReason {
  inappropriate('불쾌하거나 부적절한 사진', 'INAPPROPRIATE_PHOTO'),
  sexualOrViolent('선정적이거나 폭력적인 내용', 'SEXUAL_OR_VIOLENT'),
  hateOrDiscrimination('혐오 또는 차별적 내용', 'HATE_OR_DISCRIMINATION'),
  personalInformation('개인정보가 노출된 사진', 'PERSONAL_INFORMATION'),
  advertisement('광고 또는 외부 연락처 유도', 'ADVERTISEMENT'),
  other('기타', 'OTHER');

  const PhotoReportReason(this.label, this.code);
  final String label;
  final String code;
}

typedef PhotoReportSubmitted =
    void Function(Report report, String? partnerUserId);

class PhotoReportScreen extends ConsumerStatefulWidget {
  const PhotoReportScreen({
    super.key,
    required this.matchId,
    this.travelerName = '평범한 여행자 41',
    this.image = const NetworkImage('https://picsum.photos/id/1060/800/1000'),
    this.onSubmit,
  });

  final String matchId;
  final String travelerName;
  final ImageProvider image;
  final PhotoReportSubmitted? onSubmit;

  @override
  ConsumerState<PhotoReportScreen> createState() => _PhotoReportScreenState();
}

class _PhotoReportScreenState extends ConsumerState<PhotoReportScreen> {
  static const _previewMatchId = 'preview';
  final _descriptionController = TextEditingController();
  PhotoReportReason? _selectedReason = PhotoReportReason.inappropriate;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit(String photoId, String? partnerUserId) async {
    final reason = _selectedReason;
    if (reason == null) return;

    if (widget.matchId == _previewMatchId) {
      widget.onSubmit?.call(
        Report(
          id: 'PAR-260809-041',
          targetType: 'PHOTO',
          targetId: _previewMatchId,
          reasonCode: reason.code,
          status: 'PENDING',
          createdAt: DateTime.now(),
        ),
        null,
      );
      return;
    }

    final report = await ref
        .read(photoReportViewModelProvider.notifier)
        .submit(
          photoId: photoId,
          reasonCode: reason.code,
          detail: _descriptionController.text,
        );

    if (!mounted) return;

    if (report != null) {
      widget.onSubmit?.call(report, partnerUserId);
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
    final content = widget.matchId == _previewMatchId
        ? _buildReportContent(
            photoId: _previewMatchId,
          partnerUserId: _previewMatchId,
            image: widget.image,
            travelerName: widget.travelerName,
            isSubmitting: false,
          )
        : ref.watch(matchEvaluationViewModelProvider(widget.matchId)).when(
            loading: () => const Center(
              child: CircularProgressIndicator(
                color: DalmColors.primaryAction,
              ),
            ),
            error: (error, stackTrace) => _PhotoReportLoadFailure(
              message: error.toString().replaceFirst('NetworkException: ', ''),
              onRetry: () => ref.invalidate(
                matchEvaluationViewModelProvider(widget.matchId),
              ),
            ),
            data: (detail) => _buildReportContent(
              photoId: detail.partnerPhoto.id,
              partnerUserId: detail.partner?.id,
              image: AuthenticatedNetworkImageProvider(
                detail.partnerPhoto.imageUrl,
              ),
              travelerName: detail.partner?.nickname ?? '익명 사용자',
              isSubmitting: submitState.isSubmitting,
            ),
          );

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(
        title: '사진 신고',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: content,
      ),
    );
  }

  Widget _buildReportContent({
    required String photoId,
    required String? partnerUserId,
    required ImageProvider image,
    required String travelerName,
    required bool isSubmitting,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ReportedPhotoSummary(
            image: image,
            travelerName: travelerName,
          ),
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
          ...PhotoReportReason.values.map(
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
          const SizedBox(height: 20),
          DalmButton(
            label: '신고 접수하기',
            variant: DalmButtonVariant.destructive,
            onPressed: _selectedReason == null
                ? null
                : () => _submit(photoId, partnerUserId),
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
      ),
    );
  }
}

class _PhotoReportLoadFailure extends StatelessWidget {
  const _PhotoReportLoadFailure({
    required this.message,
    required this.onRetry,
  });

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
  const _ReportedPhotoSummary({required this.image, required this.travelerName});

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
