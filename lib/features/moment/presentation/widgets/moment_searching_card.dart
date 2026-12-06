import 'package:flutter/material.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';

class MomentSearchingCard extends StatelessWidget {
  MomentSearchingCard({super.key, required this.moment, required this.onTap})
    : assert(
        moment.status == MomentStatus.searching,
        'MomentSearchingCard에는 탐색 중인 순간만 전달할 수 있습니다.',
      );

  final MomentSummary moment;
  final VoidCallback onTap;

  static const int _totalDays = 7;
  static const double _cardAspectRatio = 2.1;
  static const double _borderRadius = 12;
  static const double _imageAspectRatio = 0.8;

  int get _remainingDays {
    return moment.remainingDays!;
  }

  int get _currentDay {
    return (_totalDays - _remainingDays + 1).clamp(1, _totalDays);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Semantics(
        button: true,
        label:
            '${moment.aiTitle ?? '닮은 순간을 찾는 중'}, '
            '$_currentDay일 차, '
            '$_remainingDays일 남음',
        child: AspectRatio(
          aspectRatio: _cardAspectRatio,
          child: Material(
            color: DalmColors.surface,
            borderRadius: BorderRadius.circular(_borderRadius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: _imageAspectRatio,
                      child: _MomentImage(imageUrl: moment.imageUrl),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _MomentInformation(
                        moment: moment,
                        currentDay: _currentDay,
                        remainingDays: _remainingDays,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MomentImage extends StatelessWidget {
  const _MomentImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: Image(
        image: AuthenticatedNetworkImageProvider(imageUrl),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const ColoredBox(
            color: DalmColors.surfaceMuted,
            child: Center(
              child: Icon(
                Icons.image_outlined,
                size: 28,
                color: DalmColors.textDisabled,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MomentInformation extends StatelessWidget {
  const _MomentInformation({
    required this.moment,
    required this.currentDay,
    required this.remainingDays,
  });

  final MomentSummary moment;
  final int currentDay;
  final int remainingDays;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_formatDate(moment.registeredAt)} · DAY $currentDay',
          style: DalmTypography.caption.copyWith(
            fontSize: 10,
            height: 1.2,
            letterSpacing: 0.2,
            color: DalmColors.secondaryAction,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          moment.aiTitle ?? '닮은 순간을 찾고 있어요.',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: DalmTypography.bodyBold.copyWith(
            color: DalmColors.textPrimary,
          ),
        ),
        const Spacer(),
        DalmProgressIndicator.linear(currentDay: currentDay, totalDays: 7),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              '$remainingDays일 남음',
              style: DalmTypography.bodyBold.copyWith(
                fontSize: 12,
                color: DalmColors.destructive,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: DalmColors.textSecondary,
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(DateTime dateTime) {
    const monthNames = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    final localDate = dateTime.toLocal();
    final month = monthNames[localDate.month - 1];
    final day = localDate.day.toString().padLeft(2, '0');

    return '$month $day';
  }
}
