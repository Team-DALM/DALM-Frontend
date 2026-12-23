import 'dart:math' as math;

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../../../l10n/l10n.dart';
import '../../../match/presentation/view_models/match_detail_view_model.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';

import '../moment_date.dart';
import '../../../../app/theme/dalm_radius.dart';

class MomentGalleryTile extends StatelessWidget {
  const MomentGalleryTile({
    super.key,
    required this.item,
    required this.onTap,
    this.thumbnail = false,
  });
  final MomentSummary item;
  final VoidCallback onTap;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) {
    // 큰 카드는 화면 폭 가까이 차므로 축소본 중 큰 것을, 작은 칸은 작은 것을 받는다.
    final photoSize = thumbnail ? DalmImageSize.thumb : DalmImageSize.medium;
    final matched = item.status == MomentStatus.matched;
    final searching = item.status == MomentStatus.searching;
    final date = momentDate(item.registeredAt);
    final days = item.remainingDays?.clamp(1, 7);
    final l10n = context.l10n;
    final dayLabel = l10n.dateMonthDay('${date.month}', date.day);
    final title =
        item.aiTitle ??
        (matched
            ? l10n.momentGalleryMatchedFallbackTitle
            : l10n.momentGalleryRecordedFallbackTitle);
    final showTitle = matched || searching;
    final label = switch (item.postcardStatus) {
      MomentPostcardStatus.received => l10n.momentGalleryPostcardNew,
      MomentPostcardStatus.sent => l10n.commonSentPostcard,
      MomentPostcardStatus.notSent => l10n.commonWritePostcard,
      MomentPostcardStatus.waiting => l10n.momentGalleryPostcardWaiting,
      MomentPostcardStatus.receivedRead => l10n.commonReceivedPostcard,
      _ => null,
    };
    final String semanticLabel;
    if (searching && days != null) {
      semanticLabel = l10n.momentGallerySemanticsSearching(
        dayLabel,
        title,
        days,
      );
    } else if (matched && label != null) {
      semanticLabel = l10n.momentGallerySemanticsPostcard(
        dayLabel,
        title,
        label,
      );
    } else {
      semanticLabel = l10n.momentGallerySemantics(dayLabel, title);
    }
    return Semantics(
      button: true,
      label: semanticLabel,
      // 아래 GestureDetector는 낭독에서 빠지므로 누르는 동작을 여기에 둔다.
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(thumbnail ? 11 : 16),
                child: AspectRatio(
                  aspectRatio: matched ? 8 / 5 : 4 / 5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _Photo(item.imageUrl, size: photoSize),
                          ),
                          if (matched && item.matchId != null) ...[
                            const SizedBox(width: 1),
                            Expanded(
                              child: _PartnerPhoto(
                                item.matchId!,
                                size: photoSize,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (!thumbnail) ...[
                        _PhotoCaption(
                          date: searching && days != null
                              ? l10n.momentDateWithDay(dayLabel, 8 - days)
                              : dayLabel,
                          title: showTitle ? title : null,
                          titleSize: matched ? 17 : 15,
                          // 발견 카드는 폭이 넓어 두 줄이면 서버의 가장 긴 제목도
                          // 들어간다. 탐색 중 카드는 폭이 좁아 네 줄까지 둔다.
                          maxTitleLines: matched ? 2 : 4,
                          label: matched ? label : null,
                        ),
                        if (matched && label != null)
                          Positioned(
                            top: 10,
                            left: 10,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: DalmRadius.small,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Text(
                                  label,
                                  style: DalmTypography.caption.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              if (searching && days != null) ...[
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: DalmProgressIndicator.linear(currentDay: 8 - days),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l10n.commonDaysLeft(days),
                      style: DalmTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 사진 아래쪽에 겹쳐 쓰는 날짜와 제목, 그리고 글자 뒤에 까는 그늘.
///
/// 영어·일본어 제목은 한국어보다 길어서 한 줄이면 잘린다. 카드에 남은 높이만큼
/// [maxTitleLines]까지 줄을 늘려 끝까지 보여 준다. 글자를 크게 키운 기기에서는
/// 줄 수를 줄여, 날짜가 위쪽 엽서 표시를 덮거나 카드 밖으로 나가지 않게 한다.
/// (가장 좁은 320pt 화면에서 글자를 최대로 키우면 한 줄이어도 표시와 겹친다.)
///
/// 줄이 늘어 글자가 위로 올라가면 그늘도 그만큼 올려서, 밝은 사진 위에서도
/// 한 줄일 때와 똑같이 읽힌다. 한 줄 제목의 그늘은 달라지지 않는다.
class _PhotoCaption extends StatelessWidget {
  const _PhotoCaption({
    required this.date,
    required this.title,
    required this.titleSize,
    required this.maxTitleLines,
    required this.label,
  });

  final String date;

  /// 지난 순간 칸처럼 제목을 쓰지 않으면 null.
  final String? title;
  final double titleSize;
  final int maxTitleLines;

  /// 위쪽 왼편의 엽서 표시. 없으면 null.
  final String? label;

  static const _left = 12.0;
  static const _right = 7.0;
  static const _bottom = 12.0;
  static const _dateGap = 3.0;

  /// 엽서 표시 위아래 안쪽 여백(10 + 5 + 5)과 표시 아래 6.
  static const _labelChrome = 26.0;

  static final _dateStyle = DalmTypography.caption.copyWith(
    color: Colors.white,
    fontWeight: FontWeight.w600,
  );

  TextStyle get _titleStyle =>
      DalmTypography.title.copyWith(fontSize: titleSize, color: Colors.white);

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return LayoutBuilder(
      builder: (context, box) {
        final (:lines, :lift) = _fitTitle(context, box.biggest);
        return DecoratedBox(
          decoration: BoxDecoration(gradient: _shade(lift)),
          child: Stack(
            children: [
              Positioned(
                left: title == null ? 7 : _left,
                right: _right,
                bottom: title == null ? 8 : _bottom,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(date, style: _dateStyle),
                    ),
                    if (title != null) ...[
                      const SizedBox(height: _dateGap),
                      Text(
                        title,
                        maxLines: lines,
                        overflow: TextOverflow.ellipsis,
                        style: _titleStyle,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 카드 안에 들어가는 제목 줄 수(1 ~ [maxTitleLines])와, 한 줄일 때보다
  /// 글자가 위로 올라간 만큼(카드 높이에 대한 비율).
  ({int lines, double lift}) _fitTitle(BuildContext context, Size card) {
    final title = this.title;
    if (title == null) return (lines: 1, lift: 0);
    final base = DefaultTextStyle.of(context).style;
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    // 실제로 쓸 글자로 잰다. 한자처럼 다른 글꼴로 그려지는 글자는 줄이 더 높다.
    TextPainter measure(String text, TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: base.merge(style)),
      textDirection: direction,
      textScaler: scaler,
      locale: locale,
      ellipsis: '\u2026',
    );
    double lineHeight(String text, TextStyle style) {
      final painter = measure(text, style)..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final label = this.label;
    final top = label == null
        ? _bottom
        : _labelChrome + lineHeight(label, DalmTypography.caption);
    final free =
        card.height - top - _bottom - lineHeight(date, _dateStyle) - _dateGap;

    final painter = measure(title, _titleStyle);
    double heightAt(int lines) {
      painter
        ..maxLines = lines
        ..layout(maxWidth: math.max(0, card.width - _left - _right));
      return painter.height;
    }

    final single = heightAt(1);
    var lines = maxTitleLines;
    while (lines > 1 && heightAt(lines) > free) {
      lines--;
    }
    final extra = heightAt(lines) - single;
    painter.dispose();
    return (lines: lines, lift: card.height > 0 ? extra / card.height : 0);
  }

  /// 아래로 갈수록 어두워지는 그늘. 글자가 [lift]만큼 올라가면 그만큼 올린다.
  static LinearGradient _shade(double lift) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: const [
      Colors.transparent,
      Color(0x11000000),
      Color(0xD9000000),
      Color(0xD9000000),
    ],
    stops: [0, math.max(0, .39 - lift), math.max(0, 1 - lift), 1],
  );
}

class _Photo extends StatelessWidget {
  const _Photo(this.url, {required this.size});
  final String url;
  final DalmImageSize size;
  @override
  Widget build(BuildContext context) => DalmPhotoFrame(
    image: AuthenticatedNetworkImageProvider(url, size: size),
    borderRadius: BorderRadius.zero,
    excludeFromSemantics: true,
  );
}

class _PartnerPhoto extends ConsumerWidget {
  const _PartnerPhoto(this.id, {required this.size});
  final String id;
  final DalmImageSize size;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final match = ref.watch(matchDetailViewModelProvider(id));
    final photo = match.value?.partnerPhoto;
    // 받는 동안에는 '사진 없음' 그림을 보이지 않는다.
    if (match.isLoading && photo == null) {
      return const ColoredBox(color: DalmColors.surfaceMuted);
    }
    if (photo == null || photo.deleted || photo.imageUrl.isEmpty) {
      return const ColoredBox(
        color: DalmColors.border,
        child: Center(
          child: Icon(CupertinoIcons.photo, color: DalmColors.textSecondary),
        ),
      );
    }
    return _Photo(photo.imageUrl, size: size);
  }
}
