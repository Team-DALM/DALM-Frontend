import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 이번 달부터 지난 달 순서로 옆으로 넘겨 보는 시선 카드.
///
/// [months]는 'YYYY-MM' 목록이고 첫 항목이 이번 달이다.
class ProfileMonthCarousel extends StatelessWidget {
  const ProfileMonthCarousel({
    super.key,
    required this.months,
    this.showPreviousIfAlone = false,
    required this.onOpen,
  });

  final List<String> months;
  final bool showPreviousIfAlone;

  /// 시선을 읽을 수 있는 달의 카드를 눌렀을 때. 이번 달이면 null을 넘긴다.
  final ValueChanged<String?> onOpen;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = (screenWidth * 0.7).clamp(220.0, 300.0);
    final cardHeight = cardWidth * 1.26;
    // 가입 전 달은 서버 조회 없이 빈 카드로만 표시한다.
    final first = showPreviousIfAlone && months.length == 1
        ? DateTime.tryParse('${months.first}-01')
        : null;
    final previous = first == null
        ? null
        : DateTime(first.year, first.month - 1);
    final cards = [
      ...months,
      if (previous != null)
        '${previous.year}-${previous.month.toString().padLeft(2, '0')}',
    ];
    return SizedBox(
      height: cardHeight,
      child: ListView.separated(
        key: const Key('profile-month-carousel'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) => SizedBox(
          width: cardWidth,
          child: _MonthCard(
            month: cards[index],
            beforeSignup: index >= months.length,
            isCurrent: index == 0,
            onOpen: onOpen,
          ),
        ),
      ),
    );
  }
}

class _MonthCard extends ConsumerWidget {
  const _MonthCard({
    required this.month,
    required this.beforeSignup,
    required this.isCurrent,
    required this.onOpen,
  });

  final String month;
  final bool beforeSignup;
  final bool isCurrent;
  final ValueChanged<String?> onOpen;

  static const _radius = BorderRadius.all(Radius.circular(18));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = beforeSignup
        ? null
        : ref.watch(
            isCurrent
                ? currentMonthMomentSummaryProvider
                : monthMomentSummaryProvider(month),
          );
    final moments = beforeSignup
        ? null
        : ref.watch(
            isCurrent
                ? currentMonthMomentsProvider
                : monthMomentsProvider(month),
          );
    final cover = moments?.value?.items.firstOrNull?.imageUrl;
    final l10n = context.l10n;
    final copy = beforeSignup
        ? _MonthCopy.empty(l10n)
        : _MonthCopy.from(summary?.value, l10n, isCurrent: isCurrent);
    final canOpen = (summary?.value?.analyzedPhotoCount ?? 0) >= 3;

    return Material(
      color: DalmColors.primaryAction,
      borderRadius: _radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('month-card-$month'),
        onTap: canOpen ? () => onOpen(isCurrent ? null : month) : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (cover != null)
              Image(
                image: AuthenticatedNetworkImageProvider(
                  cover,
                  size: DalmImageSize.medium,
                ),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            if (cover != null)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.35, 1],
                    colors: [Color(0x00000000), Color(0xB3000000)],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _monthLabel(month, l10n),
                    style: DalmTypography.bodyBold.copyWith(
                      color: DalmColors.textInverse,
                      fontSize: 13,
                    ),
                  ),
                  if (copy.headline != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      copy.headline!,
                      style: DalmTypography.title.copyWith(
                        color: DalmColors.textInverse,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ],
                  if (copy.detail != null || canOpen) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            copy.detail ?? '',
                            style: DalmTypography.caption.copyWith(
                              color: DalmColors.textInverse.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ),
                        if (canOpen)
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 24,
                            color: Colors.white,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _monthLabel(String month, AppLocalizations l10n) {
    final value = int.tryParse(month.split('-').last);
    return value == null || value < 1 || value > 12
        ? month
        : l10n.profileMonthName('$value');
  }
}

/// 달 카드에 적는 문구.
final class _MonthCopy {
  const _MonthCopy({this.headline, this.detail});

  /// 남긴 장면이 없는 달. 가입 전 달도 이 문구로 보여 준다.
  factory _MonthCopy.empty(AppLocalizations l10n) =>
      _MonthCopy(headline: l10n.profileMonthCardEmptyHeadline);

  final String? headline;
  final String? detail;

  factory _MonthCopy.from(
    MonthlyMomentSummary? summary,
    AppLocalizations l10n, {
    required bool isCurrent,
  }) {
    // 불러오는 중이거나 실패했으면 달 이름만 보여 준다.
    if (summary == null) return const _MonthCopy();

    final top = summary.topFeatures.firstOrNull;
    if (summary.analyzedPhotoCount >= 3 && top != null) {
      final share = (top.count / summary.analyzedPhotoCount * 100)
          .round()
          .clamp(0, 100);
      return _MonthCopy(
        headline: l10n.profileMonthCardTopHeadline(top.label),
        detail: l10n.profileMonthCardTopDetail(
          summary.photoCount,
          top.label,
          share,
        ),
      );
    }
    if (isCurrent) {
      return _MonthCopy(
        headline: l10n.profileMonthCardPendingHeadline,
        detail: l10n.profileMonthCardPendingDetail,
      );
    }
    if (summary.photoCount == 0) {
      return _MonthCopy.empty(l10n);
    }
    return _MonthCopy(
      headline: l10n.profileMonthCardTooFewHeadline,
      detail: l10n.profileMonthCardPhotoCount(summary.photoCount),
    );
  }
}
