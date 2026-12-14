import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../domain/entities/home_overview.dart';
import '../../domain/entities/home_searching_moment.dart';
import '../../domain/entities/home_today_photo.dart';
import '../../../../app/theme/dalm_radius.dart';

String _date(DateTime time) {
  final local = time.toLocal();
  return '${local.month}월 ${local.day}일';
}

class HomeTodaySection extends StatelessWidget {
  const HomeTodaySection({
    super.key,
    required this.home,
    required this.viewed,
    required this.onUpload,
    required this.onRetry,
    required this.onMatch,
    required this.onDetail,
  });
  final HomeOverview home;
  final bool viewed;
  final VoidCallback onUpload;
  final VoidCallback onRetry;
  final ValueChanged<String> onMatch;
  final ValueChanged<String> onDetail;

  @override
  Widget build(BuildContext context) {
    final photo = home.todayPhoto;
    if (photo == null) {
      final failed = home.failedSections.contains(HomeSection.today);
      return _Slide(
        light: true,
        background: Image.asset(
          'assets/images/home_morning.png',
          fit: BoxFit.cover,
        ),
        date: '오늘  ·  ${_date(DateTime.now())}',
        title: failed ? '오늘의 사진을 불러오지 못했어요.' : '오늘은 어떤 장면을\n남기고 싶나요?',
        footer: failed
            ? _Action('다시 시도', onRetry, dark: true)
            : home.canRegister
            ? _Action('오늘 사진 올리기', onUpload, dark: true, upload: true)
            : const Text('지금은 사진을 등록할 수 없어요.'),
      );
    }
    final date = '오늘  ·  ${_date(photo.registeredAt)}';
    final image = HomePhoto(photo.imageUrl);
    switch (photo.status) {
      case HomeTodayPhotoStatus.searching:
        return _Slide(
          background: image,
          date: date,
          title: photo.aiTitle ?? '오늘의 장면을 남겼어요',
          onTap: () => onDetail(photo.id),
        );
      case HomeTodayPhotoStatus.validating:
        return _Slide(
          background: image,
          date: date,
          title: '오늘의 장면을 살펴보고 있어요',
          footer: const _AnalyzingBadge(),
        );
      case HomeTodayPhotoStatus.rejected:
        final retry = photo.rejectionCode == 'VALIDATION_FAILED';
        return _Slide(
          background: image,
          date: date,
          title: retry ? '사진을 확인하지 못했어요' : '이 장면은 남기기 어려워요',
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                photo.rejectionMessage ??
                    (retry ? '잠시 후 다시 등록해 주세요.' : '다른 사진을 선택해 주세요.'),
              ),
              const SizedBox(height: 10),
              _Action(retry ? '사진 다시 등록하기' : '다른 사진 선택하기', onUpload),
            ],
          ),
        );
      case HomeTodayPhotoStatus.matched:
        final match = photo.match!;
        void open() => onMatch(match.matchId);
        final partner = HomePhoto(match.partnerImageUrl);
        return _Slide(
          date: date,
          title: '닮은 순간을 발견했어요',
          onTap: open,
          background: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: image),
                  const SizedBox(
                    width: 1,
                    child: ColoredBox(color: Colors.white54),
                  ),
                  Expanded(
                    child: viewed
                        ? partner
                        : ClipRect(
                            child: ImageFiltered(
                              imageFilter: ui.ImageFilter.blur(
                                sigmaX: 22,
                                sigmaY: 22,
                                tileMode: TileMode.clamp,
                              ),
                              child: partner,
                            ),
                          ),
                  ),
                ],
              ),
              const CircleAvatar(
                radius: 4,
                backgroundColor: DalmColors.emotionalAccent,
              ),
            ],
          ),
          footer: _Action(viewed ? '두 사진이 닮은 이유' : '닮은 순간 열기', open),
        );
    }
  }
}

class PreviousPhotoSlide extends StatelessWidget {
  const PreviousPhotoSlide({
    super.key,
    required this.photo,
    required this.onTap,
  });
  final HomeSearchingMoment photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = photo.remainingDays;
    return _Slide(
      background: HomePhoto(photo.imageUrl),
      date: [
        _date(photo.registeredAt),
        if (days != null) '${(8 - days).clamp(1, 7)}일째',
      ].join('  ·  '),
      title: photo.aiTitle ?? '닮은 순간을 찾고 있어요.',
      onTap: onTap,
    );
  }
}

class HomePhoto extends StatelessWidget {
  const HomePhoto(this.url, {super.key});
  final String url;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: DalmColors.secondaryAction,
    child: Image(
      image: AuthenticatedNetworkImageProvider(url),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(Icons.image_outlined, color: Colors.white70),
      ),
    ),
  );
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.background,
    required this.date,
    required this.title,
    this.footer,
    this.onTap,
    this.light = false,
  });
  final Widget background;
  final String date;
  final String title;
  final Widget? footer;
  final VoidCallback? onTap;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final color = light ? DalmColors.textPrimary : Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          background,
          if (!light)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black38,
                    Colors.transparent,
                    Colors.transparent,
                    Color(0xb8000000),
                  ],
                  stops: [0, .32, .45, 1],
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              MediaQuery.paddingOf(context).top + 56,
              20,
              44,
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: SingleChildScrollView(
                primary: false,
                child: DefaultTextStyle(
                  style: DalmTypography.body.copyWith(color: color),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date,
                        style: DalmTypography.bodyBold.copyWith(
                          fontSize: 12,
                          letterSpacing: .6,
                          color: light
                              ? DalmColors.secondaryAction
                              : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (light
                                    ? DalmTypography.serifDisplay
                                    : DalmTypography.title)
                                .copyWith(
                                  fontSize: light ? 27 : 29,
                                  height: 1.27,
                                  color: color,
                                ),
                      ),
                      if (footer != null) ...[
                        const SizedBox(height: 12),
                        footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(
    this.label,
    this.onTap, {
    this.dark = false,
    this.upload = false,
  });
  final String label;
  final VoidCallback onTap;
  final bool dark;
  final bool upload;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      minimumSize: Size(0, dark ? 40 : 34),
      shape: DalmRadius.smallShape,
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: dark ? DalmColors.primaryAction : Colors.black45,
      foregroundColor: Colors.white,
      side: dark ? null : const BorderSide(color: Colors.white38),
      textStyle: DalmTypography.button.copyWith(fontSize: dark ? 14 : 13),
      padding: EdgeInsets.symmetric(horizontal: dark ? 16 : 14, vertical: 7),
    ),
    iconAlignment: upload ? IconAlignment.start : IconAlignment.end,
    icon: Icon(upload ? Icons.add : Icons.arrow_forward_rounded, size: 16),
    label: Text(label),
  );
}

class _AnalyzingBadge extends StatelessWidget {
  const _AnalyzingBadge();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black45,
      borderRadius: DalmRadius.small,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              '사진 분석 중',
              style: DalmTypography.bodyBold.copyWith(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
