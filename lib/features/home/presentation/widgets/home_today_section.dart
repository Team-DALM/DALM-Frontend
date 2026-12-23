import 'dart:io';
import 'dart:ui' as ui;

import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/formatters/dalm_date.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../domain/entities/home_overview.dart';
import '../states/home_today_pending_upload.dart';
import '../../domain/entities/home_searching_moment.dart';
import '../../domain/entities/home_today_photo.dart';
import '../../../../app/theme/dalm_radius.dart';
import '../../../../core/widgets/dalm_photo_fade.dart';
import '../../../../core/widgets/dalm_spinner.dart';
import '../../../../core/widgets/dalm_word_text.dart';

class HomeTodaySection extends StatelessWidget {
  const HomeTodaySection({
    super.key,
    required this.home,
    required this.viewed,
    required this.onUpload,
    required this.onRetry,
    required this.onMatch,
    required this.onDetail,
    this.pendingUpload,
    this.onPendingUploadTap,
  });
  final HomeOverview home;
  final bool viewed;
  final VoidCallback onUpload;
  final VoidCallback onRetry;
  final ValueChanged<String> onMatch;
  final ValueChanged<String> onDetail;
  final HomeTodayPendingUpload? pendingUpload;
  final VoidCallback? onPendingUploadTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // 기기에서 올리는 중인 사진이 서버의 오늘 상태보다 새롭다.
    if (pendingUpload case final pending?) {
      return _pendingSlide(context, pending);
    }
    final photo = home.todayPhoto;
    if (photo == null) {
      final failed = home.failedSections.contains(HomeSection.today);
      return _Slide(
        light: true,
        background: Image.asset(
          'assets/images/home_morning.png',
          fit: BoxFit.cover,
        ),
        date: _todayWithWeekday(l10n),
        title: failed ? l10n.homeTodayLoadFailed : l10n.homeTodayPrompt,
        footer: failed
            ? _MainAction(l10n.commonRetry, onRetry)
            : home.canRegister
            ? _MainAction(l10n.homeTodayUpload, onUpload)
            : Text(l10n.homeTodayCannotRegister),
      );
    }
    final date = l10n.homeTodayStamp(dalmMonthDay(photo.registeredAt));
    final image = HomePhoto(photo.imageUrl);
    switch (photo.status) {
      case HomeTodayPhotoStatus.searching:
        return _Slide(
          background: image,
          date: date,
          title: photo.aiTitle ?? l10n.homeTodaySearchingTitle,
          onTap: () => onDetail(photo.id),
        );
      case HomeTodayPhotoStatus.validating:
        return _Slide(
          background: image,
          date: date,
          title: l10n.homeTodayValidatingTitle,
          footer: const _AnalyzingBadge(),
        );
      case HomeTodayPhotoStatus.rejected:
        final retry = photo.rejectionCode == 'VALIDATION_FAILED';
        return _Slide(
          background: image,
          date: date,
          title: retry
              ? l10n.commonPhotoCheckFailed
              : l10n.homeTodayRejectedTitle,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DalmWordText(
                photo.rejectionMessage ??
                    (retry
                        ? l10n.homeTodayRetryLater
                        : l10n.homeTodayChooseAnother),
              ),
              const SizedBox(height: 10),
              _Action(
                retry ? l10n.homeTodayReupload : l10n.commonChooseAnotherPhoto,
                onUpload,
              ),
            ],
          ),
        );
      case HomeTodayPhotoStatus.matched:
        final match = photo.match!;
        void open() => onMatch(match.matchId);
        final partner = HomePhoto(match.partnerImageUrl);
        return _Slide(
          date: date,
          title: l10n.homeTodayMatchedTitle,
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
          footer: _Action(
            viewed ? l10n.homeTodayWhySimilar : l10n.homeOpenSimilarMoment,
            open,
          ),
        );
    }
  }

  /// `12월 23일 수요일`
  static String _todayWithWeekday(AppLocalizations l10n) {
    final now = DateTime.now();
    return l10n.homeTodayDate(dalmMonthDay(now), '${now.weekday % 7}');
  }

  Widget _pendingSlide(BuildContext context, HomeTodayPendingUpload pending) {
    final l10n = context.l10n;
    final onTap = onPendingUploadTap ?? () {};
    final failed = pending.status == HomeTodayPendingUploadStatus.failed;
    return _Slide(
      key: const Key('homeTodayPendingUpload'),
      background: ColoredBox(
        color: DalmColors.photoPlaceholder,
        child: Image.file(
          File(pending.imagePath),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
      date: l10n.homeTodayStamp(dalmMonthDay(DateTime.now())),
      title: failed
          ? l10n.homeTodayUploadFailedTitle
          : l10n.homeTodayUploadingTitle,
      onTap: failed ? null : onTap,
      footer: failed
          ? _Action(l10n.commonRetry, onTap)
          : _AnalyzingBadge(
              label: pending.status == HomeTodayPendingUploadStatus.retrying
                  ? l10n.homeTodayUploadRetrying
                  : l10n.homeTodayUploading(pending.percent),
            ),
    );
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
    final l10n = context.l10n;
    final days = photo.remainingDays;
    final date = dalmMonthDay(photo.registeredAt);
    return _Slide(
      background: HomePhoto(photo.imageUrl),
      date: days == null
          ? date
          : l10n.homeMomentStamp(date, (8 - days).clamp(1, 7)),
      title: photo.aiTitle ?? l10n.commonSearchingForMoment,
      onTap: onTap,
    );
  }
}

class HomePhoto extends StatelessWidget {
  const HomePhoto(this.url, {super.key});
  final String url;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: DalmColors.photoPlaceholder,
    child: Image(
      image: AuthenticatedNetworkImageProvider(url, size: DalmImageSize.medium),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      frameBuilder: dalmPhotoFade,
      errorBuilder: (_, _, _) => const Center(
        child: Icon(CupertinoIcons.photo, color: Colors.white70),
      ),
    ),
  );
}

class _Slide extends StatelessWidget {
  const _Slide({
    super.key,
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
                // 글씨를 크게 키워 넘치면 맨 아래 단추부터 보이게 한다.
                reverse: true,
                child: DefaultTextStyle(
                  style: DalmTypography.body.copyWith(color: color),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date,
                        style: DalmTypography.body.copyWith(
                          color: light ? DalmColors.textInk : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DalmWordText(
                        title,
                        // 사진 제목은 길 수 있어 두 줄까지만 쓴다.
                        maxLines: light ? null : 2,
                        overflow: light ? null : TextOverflow.ellipsis,
                        style: DalmTypography.display.copyWith(color: color),
                      ),
                      if (footer != null) ...[
                        SizedBox(height: light ? 20 : 12),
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

/// 오늘 사진을 올리는 이 화면의 가장 큰 행동.
class _MainAction extends StatelessWidget {
  const _MainAction(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      textStyle: DalmTypography.button.copyWith(fontSize: 16),
    ),
    child: Text(label),
  );
}

/// 사진 위에 얹는 작은 버튼.
class _Action extends StatelessWidget {
  const _Action(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 34),
      shape: DalmRadius.smallShape,
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: Colors.black45,
      foregroundColor: Colors.white,
      side: const BorderSide(color: Colors.white38),
      textStyle: DalmTypography.button.copyWith(fontSize: 13),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    ),
    iconAlignment: IconAlignment.end,
    icon: const Icon(CupertinoIcons.arrow_right, size: 15),
    label: Text(label),
  );
}

class _AnalyzingBadge extends StatelessWidget {
  const _AnalyzingBadge({this.label});

  /// 없으면 사진 분석 중 문구를 쓴다.
  final String? label;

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
          const DalmSpinner(size: 16, color: Colors.white),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label ?? context.l10n.homeTodayAnalyzing,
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
