import 'dart:math' as math;

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/formatters/dalm_date.dart';
import '../../domain/entities/home_searching_moment.dart';
import 'home_today_section.dart';

class HomeAccordion extends StatefulWidget {
  const HomeAccordion({
    super.key,
    required this.photos,
    required this.selected,
    required this.compact,
    required this.onTap,
    required this.onAll,
  });

  final List<HomeSearchingMoment> photos;
  final int selected;
  final bool compact;
  final ValueChanged<int> onTap;
  final VoidCallback onAll;

  @override
  State<HomeAccordion> createState() => _HomeAccordionState();
}

class _HomeAccordionState extends State<HomeAccordion> {
  final _scroll = ScrollController(keepScrollOffset: false);
  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 340);

  @override
  void didUpdateWidget(HomeAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected &&
        oldWidget.compact == widget.compact) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || widget.photos.length < 2) return;
      final offset =
          _scroll.position.maxScrollExtent *
          widget.selected /
          (widget.photos.length - 1);
      if (_duration == Duration.zero) {
        _scroll.jumpTo(offset);
      } else {
        _scroll.animateTo(
          offset,
          duration: _duration,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.photos.length;
    final photo = widget.photos[widget.selected];
    final days = photo.remainingDays;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.homeSearchingMomentsTitle,
                        style: DalmTypography.title,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: DalmTypography.title.copyWith(
                        color: DalmColors.secondaryAction,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: widget.onAll,
                style: TextButton.styleFrom(
                  foregroundColor: DalmColors.textWarm,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.commonSeeAll, style: DalmTypography.caption),
                    const Icon(Icons.chevron_right, size: 17),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 6.0;
              final available = constraints.maxWidth - gap * (count - 1);
              // 6장일 때도 각 사진과 간격을 합쳐 최소 44px를 확보한다.
              const minStrip = 44.0 - gap;
              final preferred = available * (count == 2 ? .65 : .55);
              final expanded = math
                  .min(preferred, available - minStrip * (count - 1))
                  .clamp(140.0, 216.0);
              final narrow = math.max(
                minStrip,
                (available - expanded) / (count - 1),
              );
              final thumb = (expanded + narrow * (count - 1)) / count;
              final height = (MediaQuery.sizeOf(context).height * .245).clamp(
                164.0,
                248.0,
              );
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: _scroll,
                child: Row(
                  children: [
                    for (int i = 0; i < count; i++) ...[
                      if (i > 0) const SizedBox(width: gap),
                      _Panel(
                        key: ValueKey(widget.photos[i].id),
                        photo: widget.photos[i],
                        selected: i == widget.selected,
                        compact: widget.compact,
                        width: widget.compact
                            ? thumb
                            : (i == widget.selected ? expanded : narrow),
                        height: height,
                        duration: _duration,
                        onTap: () => widget.onTap(i),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          if (days != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Progress(days: days, duration: _duration),
                ),
                const SizedBox(width: 14),
                Text(l10n.commonDaysLeft(days), style: DalmTypography.bodyBold),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    super.key,
    required this.photo,
    required this.selected,
    required this.compact,
    required this.width,
    required this.height,
    required this.duration,
    required this.onTap,
  });
  final HomeSearchingMoment photo;
  final bool selected;
  final bool compact;
  final double width;
  final double height;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = dalmMonthDay(photo.registeredAt);
    final days = photo.remainingDays;
    final title = photo.aiTitle ?? l10n.commonSearchingForMoment;
    final stamp = days == null
        ? date
        : l10n.homeMomentStamp(date, (8 - days).clamp(1, 7));
    return Semantics(
      button: true,
      selected: selected,
      label: '$stamp, $title',
      hint: compact && selected
          ? l10n.homeAccordionHintDetail
          : selected || compact
          ? l10n.homeAccordionHintEnlarge
          : l10n.homeAccordionHintExpand,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeInOutCubic,
          width: width,
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected && compact
                  ? DalmColors.accentAction
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              HomePhoto(photo.imageUrl),
              if (!compact && selected)
                LayoutBuilder(
                  builder: (context, box) {
                    if (box.maxWidth < 106) return const SizedBox.shrink();
                    return Opacity(
                      opacity: ((box.maxWidth - 106) / 32).clamp(0.0, 1.0),
                      child: Container(
                        alignment: Alignment.bottomLeft,
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black87],
                            stops: [.42, 1],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stamp,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DalmTypography.caption.copyWith(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: DalmTypography.bodyBold.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.days, required this.duration});
  final int days;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: duration,
    curve: Curves.easeInOutCubic,
    tween: Tween(end: ((7 - days) / 6).clamp(0.0, 1.0)),
    builder: (context, value, _) => SizedBox(
      height: 14,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Container(
              height: 2,
              width: double.infinity,
              color: DalmColors.border,
              child: FractionallySizedBox(
                widthFactor: value,
                alignment: Alignment.centerLeft,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        DalmColors.secondaryAction,
                        DalmColors.emotionalAccent,
                        DalmColors.destructive,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment(value * 2 - 1, 0),
            child: const CircleAvatar(
              radius: 7,
              backgroundColor: DalmColors.emotionalAccent,
            ),
          ),
        ],
      ),
    ),
  );
}
