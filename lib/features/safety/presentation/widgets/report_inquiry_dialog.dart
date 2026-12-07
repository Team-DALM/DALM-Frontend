import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showReportInquiryDialog(
  BuildContext context, {
  required String reportId,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => ReportInquiryDialog(
      reportId: reportId,
      rootContext: context,
    ),
  );
}

class ReportInquiryDialog extends StatelessWidget {
  const ReportInquiryDialog({
    super.key,
    required this.reportId,
    required this.rootContext,
  });

  final String reportId;
  final BuildContext rootContext;

  Future<void> _copyEmail(BuildContext context, {String? message}) async {
    await Clipboard.setData(
      const ClipboardData(text: AppConfig.supportEmail),
    );
    if (!context.mounted) return;

    Navigator.of(context).pop();
    ScaffoldMessenger.of(rootContext).showSnackBar(
      SnackBar(content: Text(message ?? '문의 이메일 주소를 복사했어요.')),
    );
  }

  Future<void> _openEmailApp(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      queryParameters: {
        'subject': '[DALM 문의] 신고 내역 관련 문의',
        'body': '신고 번호: $reportId\n\n문의 내용을 작성해주세요.',
      },
    );

    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (context.mounted) Navigator.of(context).pop();
        return;
      }
    } on Object {
      // 이메일 앱을 열 수 없으면 아래에서 주소 복사로 대체한다.
    }

    if (!context.mounted) return;
    await _copyEmail(
      context,
      message: '이메일 앱을 열 수 없어 문의 주소를 복사했어요.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: DalmColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 20),
                color: DalmColors.textWarm,
              ),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: DalmColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.mail_outline_rounded,
                size: 26,
                color: DalmColors.textWarm,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '추가로 불편한 점이 있나요?',
              textAlign: TextAlign.center,
              style: DalmTypography.bodyBold.copyWith(
                fontSize: 16,
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '신고 처리와 관련해 궁금한 점이 있다면\n문의해주세요.',
              textAlign: TextAlign.center,
              style: DalmTypography.caption.copyWith(
                fontSize: 11,
                height: 1.6,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: DalmColors.surfaceMuted,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                AppConfig.supportEmail,
                style: DalmTypography.bodyBold.copyWith(
                  fontSize: 13,
                  color: DalmColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '신고 번호 $reportId',
              style: DalmTypography.caption.copyWith(
                fontSize: 9,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                onPressed: () => _openEmailApp(context),
                style: FilledButton.styleFrom(
                  backgroundColor: DalmColors.primaryAction,
                  foregroundColor: DalmColors.textInverse,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: Text(
                  '이메일 앱 열기',
                  style: DalmTypography.bodyBold.copyWith(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => _copyEmail(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: DalmColors.textWarm,
                  side: const BorderSide(color: DalmColors.warmBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: Text(
                  '이메일 복사',
                  style: DalmTypography.bodyBold.copyWith(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
