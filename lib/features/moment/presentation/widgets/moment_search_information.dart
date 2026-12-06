import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';

class MomentSearchInformation extends StatelessWidget {
  const MomentSearchInformation({
    super.key,
    this.isExpired = false,
    this.isMatched = false,
  });

  final bool isExpired;
  final bool isMatched;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DalmColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InformationRow(
              label: '탐색 기간',
              value: isMatched
                  ? '매칭 완료'
                  : isExpired
                  ? '7일 탐색 종료'
                  : '최근 7일',
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: DalmColors.border),
            ),
            _InformationRow(
              label: 'AI 분석',
              value: isMatched
                  ? '닮은 장면 발견'
                  : isExpired
                  ? '탐색 완료'
                  : '구도 · 빛 · 분위기 비교 중',
            ),
            const SizedBox(height: 10),
            Text(
              '사진의 촬영 정보는 상대에게 공개되지 않아요.',
              style: DalmTypography.caption.copyWith(
                fontSize: 10,
                color: DalmColors.secondaryAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InformationRow extends StatelessWidget {
  const _InformationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            textAlign: TextAlign.right,
            style: DalmTypography.bodyBold,
          ),
        ),
      ],
    );
  }
}
