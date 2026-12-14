import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dalm/app/theme/dalm_radius.dart';

Future<void> showReportInquiryDialog(
  BuildContext context, {
  required String reportId,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) =>
        ReportInquiryDialog(reportId: reportId, rootContext: context),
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
    await Clipboard.setData(const ClipboardData(text: AppConfig.supportEmail));
    if (!context.mounted) return;

    Navigator.of(context).pop();
    ScaffoldMessenger.of(rootContext)
        .showSnackBar(SnackBar(content: Text(message ?? '문의 이메일 주소를 복사했어요.')));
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
    await _copyEmail(context, message: '이메일 앱을 열 수 없어 문의 주소를 복사했어요.');
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: DalmColors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '추가로 불편한 점이 있나요?',
                    style: DalmTypography.title.copyWith(
                      fontSize: 18,
                      height: 1.35,
                      color: DalmColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close, size: 20),
                  color: DalmColors.textWarm,
                  tooltip: '닫기',
                ),
              ],
            ),
            Text(
              '신고 처리와 관련해 궁금한 점이 있다면 문의해주세요.',
              style: DalmTypography.caption.copyWith(
                height: 1.45,
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: DalmColors.border),
            _InquiryRow(label: '문의 이메일', value: AppConfig.supportEmail),
            // 번호 앞에 붙어 오는 "신고 "는 이름과 겹쳐서 뺀다.
            _InquiryRow(
              label: '신고 번호',
              value: reportId.replaceFirst(RegExp(r'^신고\s+'), ''),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: () => _openEmailApp(context),
                style: FilledButton.styleFrom(
                  backgroundColor: DalmColors.primaryAction,
                  foregroundColor: DalmColors.textInverse,
                  shape: DalmRadius.buttonShape,
                ),
                child: const Text('이메일 앱 열기', style: DalmTypography.button),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => _copyEmail(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: DalmColors.textPrimary,
                  side: const BorderSide(color: DalmColors.warmBorder),
                  shape: DalmRadius.buttonShape,
                ),
                child: const Text('이메일 복사', style: DalmTypography.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 이름은 왼쪽, 값은 오른쪽에 두는 줄.
class _InquiryRow extends StatelessWidget {
  const _InquiryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Text(
              label,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: DalmTypography.body.copyWith(
                  fontSize: 15,
                  color: DalmColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
