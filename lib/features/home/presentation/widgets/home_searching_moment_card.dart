import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../domain/entities/home_searching_moment.dart';

class HomeSearchingMomentCard extends StatelessWidget {
  const HomeSearchingMomentCard({
    super.key,
    required this.moment,
    required this.onTap,
  });

  final HomeSearchingMoment moment;
  final VoidCallback onTap;

  static const int _totalDays = 7;

  static const _radius = BorderRadius.all(Radius.circular(16));

  /// 서버가 내려준 남은 일수를 현재 탐색 일차로 변환합니다.
  ///
  /// 7일 남음 → DAY 1
  /// 4일 남음 → DAY 4
  /// 1일 남음 → DAY 7
  int? get _currentDay {
    final remainingDays = moment.remainingDays;
    if (remainingDays == null) return null;
    return (_totalDays - remainingDays + 1).clamp(1, _totalDays);
  }

  @override
  Widget build(BuildContext context) {
    final day = _currentDay;
    final title = moment.aiTitle?.trim();
    final displayTitle = title == null || title.isEmpty
        ? '닮은 순간을 찾고 있어요.'
        : title;
    final remaining = moment.remainingDays;
    final status = remaining == null ? '탐색 중' : '$remaining일 남음';

    return Semantics(
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      label: [displayTitle, if (day != null) '탐색 $day일 차', status].join(', '),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: Color(0x0811141B),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: DalmColors.surface,
          borderRadius: _radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 9, 16, 9),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 88,
                      height: 110,
                      child: _MomentImage(imageUrl: moment.imageUrl),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: _buildInfo(displayTitle, day, status)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(String displayTitle, int? day, String status) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 94),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    _formatDate(moment.registeredAt),
                    if (day != null) 'DAY $day',
                  ].join('  ·  '),
                  style: DalmTypography.caption.copyWith(
                    fontSize: 11,
                    letterSpacing: 0.4,
                    color: DalmColors.secondaryAction,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: DalmColors.textSecondary,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              displayTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: DalmTypography.serifHeadline.copyWith(
                fontSize: 18,
                height: 1.3,
                color: DalmColors.textPrimary,
              ),
            ),
          ),
          _SearchProgress(day: day, status: status),
        ],
      ),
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

class _MomentImage extends StatelessWidget {
  const _MomentImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Image(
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
    );
  }
}

class _SearchProgress extends StatelessWidget {
  const _SearchProgress({required this.day, required this.status});

  final int? day;
  final String status;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      status,
      style: DalmTypography.bodyBold.copyWith(
        fontSize: 12,
        color: DalmColors.textWarm,
      ),
    );
    final currentDay = day;
    if (currentDay == null) return label;

    final progress = DalmProgressIndicator.linear(
      currentDay: currentDay,
      totalDays: HomeSearchingMomentCard._totalDays,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <
            112 + MediaQuery.textScalerOf(context).scale(54)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [progress, const SizedBox(height: 4), label],
          );
        }
        return Row(
          children: [
            Expanded(child: progress),
            const SizedBox(width: 10),
            label,
          ],
        );
      },
    );
  }
}
