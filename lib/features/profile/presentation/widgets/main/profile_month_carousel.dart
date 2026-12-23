import 'dart:math' as math;

import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_photo_fade.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/monthly_moment_summary.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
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
    // 글씨를 크게 쓰면 카드를 넓히고, 그래도 글이 넘치면 그만큼 높이를 늘린다.
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final cardWidth = largeText
        ? (screenWidth * 0.86).clamp(220.0, 360.0)
        : (screenWidth * 0.7).clamp(220.0, 300.0);
    final cardHeight = largeText
        ? math.max(cardWidth * 1.26, _MonthCard.textHeight(context, cardWidth))
        : cardWidth * 1.26;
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
        itemBuilder: (context, index) {
          final card = _MonthCard(
            month: cards[index],
            beforeSignup: index >= months.length,
            isCurrent: index == 0,
            onOpen: onOpen,
          );
          return SizedBox(
            width: cardWidth,
            child: index == 0 || index >= months.length
                ? card
                : _ReloadFailedMonth(month: cards[index], child: card),
          );
        },
      ),
    );
  }
}

/// 받지 못한 지난 달은 카드가 다시 화면에 들어올 때 새로 받는다.
/// 이번 달은 나 탭에 들어올 때마다 새로 받으므로 필요 없다.
class _ReloadFailedMonth extends ConsumerStatefulWidget {
  const _ReloadFailedMonth({required this.month, required this.child});

  final String month;
  final Widget child;

  @override
  ConsumerState<_ReloadFailedMonth> createState() => _ReloadFailedMonthState();
}

class _ReloadFailedMonthState extends ConsumerState<_ReloadFailedMonth> {
  @override
  void initState() {
    super.initState();
    _reloadIfFailed(monthMomentsProvider(widget.month));
    _reloadIfFailed(monthMomentSummaryProvider(widget.month));
  }

  void _reloadIfFailed<T>(FutureProvider<T> provider) {
    if (!ref.exists(provider)) return;
    final loaded = ref.read(provider);
    if (loaded.hasError && !loaded.hasValue) ref.invalidate(provider);
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
  static const _padding = 18.0;
  static const _gap = 8.0;
  static const _arrowSize = 22.0;

  static final _monthStyle = DalmTypography.bodyBold.copyWith(
    color: DalmColors.textInverse,
    fontSize: 13,
  );
  static final _headlineStyle = DalmTypography.title.copyWith(
    color: DalmColors.textInverse,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );
  static final _detailStyle = DalmTypography.caption.copyWith(
    color: DalmColors.textInverse.withValues(alpha: 0.8),
  );

  /// 카드에 적을 수 있는 가장 긴 문구까지 잘리지 않고 들어가는 높이.
  ///
  /// 달마다 문구를 받아 오는 때가 달라, 받은 문구 대신 나올 수 있는 문구를 모두 잰다.
  static double textHeight(BuildContext context, double cardWidth) {
    final l10n = context.l10n;
    final baseStyle = DefaultTextStyle.of(context).style;
    final textScaler = MediaQuery.textScalerOf(context);
    final width = cardWidth - _padding * 2;

    double measure(String text, TextStyle style, double maxWidth) {
      final painter = TextPainter(
        text: DalmWordText.span(text, baseStyle.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: textScaler,
      )..layout(maxWidth: maxWidth);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    var tallest = 0.0;
    for (final copy in _MonthCopy.all(l10n)) {
      var height = 0.0;
      if (copy.headline case final headline?) {
        height += _gap + measure(headline, _headlineStyle, width);
      }
      if (copy.detail case final detail?) {
        height += _gap + measure(detail, _detailStyle, width - _arrowSize);
      }
      tallest = math.max(tallest, height);
    }
    final month = measure(_monthLabel('12', l10n), _monthStyle, width);
    return (_padding * 2 + month + tallest).ceilToDouble();
  }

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
                frameBuilder: dalmPhotoFade,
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
              padding: const EdgeInsets.all(_padding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_monthLabel(month, l10n), style: _monthStyle),
                  if (copy.headline != null) ...[
                    const SizedBox(height: _gap),
                    DalmWordText(copy.headline!, style: _headlineStyle),
                  ],
                  if (copy.detail != null || canOpen) ...[
                    const SizedBox(height: _gap),
                    Row(
                      children: [
                        Expanded(
                          child: DalmWordText(
                            copy.detail ?? '',
                            style: _detailStyle,
                          ),
                        ),
                        if (canOpen)
                          const Icon(
                            CupertinoIcons.arrow_right,
                            size: _arrowSize,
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

  factory _MonthCopy.top(
    AppLocalizations l10n, {
    required String label,
    required int photoCount,
    required int share,
  }) => _MonthCopy(
    headline: l10n.profileMonthCardTopHeadline(label),
    detail: l10n.profileMonthCardTopDetail(photoCount, label, share),
  );

  factory _MonthCopy.pending(AppLocalizations l10n) => _MonthCopy(
    headline: l10n.profileMonthCardPendingHeadline,
    detail: l10n.profileMonthCardPendingDetail,
  );

  factory _MonthCopy.tooFew(AppLocalizations l10n, int photoCount) =>
      _MonthCopy(
        headline: l10n.profileMonthCardTooFewHeadline,
        detail: l10n.profileMonthCardPhotoCount(photoCount),
      );

  /// 카드에 나올 수 있는 문구 모두. 이름은 서버가 주는 태그 중 가장 긴 축으로 채운다.
  static List<_MonthCopy> all(AppLocalizations l10n) => [
    _MonthCopy.empty(l10n),
    _MonthCopy.pending(l10n),
    _MonthCopy.tooFew(l10n, 2),
    _MonthCopy.top(l10n, label: 'someone walking', photoCount: 31, share: 100),
  ];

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
      return _MonthCopy.top(
        l10n,
        label: top.label,
        photoCount: summary.photoCount,
        share: share,
      );
    }
    if (isCurrent) return _MonthCopy.pending(l10n);
    if (summary.photoCount == 0) {
      return _MonthCopy.empty(l10n);
    }
    return _MonthCopy.tooFew(l10n, summary.photoCount);
  }
}
