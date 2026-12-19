import 'dart:math' as math;

import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dalm/core/widgets/dalm_wordmark.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../states/home_today_pending_upload.dart';
import '../../domain/entities/home_overview.dart';
import '../../domain/entities/home_searching_moment.dart';
import 'home_accordion.dart';
import 'home_empty_searching_section.dart';
import 'home_recent_match_section.dart';
import 'home_searching_moment_section.dart';
import 'home_today_section.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({
    super.key,
    required this.home,
    required this.hasUnread,
    required this.onNotifications,
    required this.onAllMoments,
    this.todayMatchViewed = false,
    required this.onRefresh,
    required this.onPhotoUpload,
    required this.onMatchTap,
    required this.onSearchingMomentTap,
    this.pendingUpload,
    this.onPendingUploadTap,
  });

  final HomeOverview home;
  final bool hasUnread;
  final VoidCallback onNotifications;
  final VoidCallback onAllMoments;
  final Future<void> Function() onRefresh;
  final bool todayMatchViewed;
  final VoidCallback onPhotoUpload;

  /// 기기에서 아직 올리는 중이거나 보내지 못한 오늘의 사진.
  final HomeTodayPendingUpload? pendingUpload;
  final VoidCallback? onPendingUploadTap;
  final ValueChanged<String> onMatchTap;
  final ValueChanged<String> onSearchingMomentTap;

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final _pages = PageController(keepPage: false);
  final _scroll = ScrollController();
  int _page = 0;
  int _selected = 0;
  int? _target;
  late List<HomeSearchingMoment> _photos = _previousPhotos();

  List<HomeSearchingMoment> _previousPhotos() {
    final home = widget.home;
    final seen = {home.todayPhoto?.id};
    return home.searchingMoments.where((m) => seen.add(m.id)).take(6).toList();
  }

  @override
  void didUpdateWidget(HomeContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.home, widget.home)) return;
    final id = _photos.isEmpty ? null : _photos[_selected].id;
    _photos = _previousPhotos();
    final index = _photos.indexWhere((photo) => photo.id == id);
    _selected = index < 0 ? 0 : index;
    final next = _page == 0 ? 0 : index + 1;
    if (next != _page || _target != null) {
      _page = next;
      _target = null;
      if (_pages.hasClients) _pages.jumpToPage(next);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onPage(int page) {
    if (page > _photos.length || (_target != null && _target != page)) return;
    setState(() {
      _page = page;
      if (page > 0) _selected = page - 1;
    });
  }

  Future<void> _open(int index) async {
    final page = index + 1;
    if (page == _page && _target == null) {
      widget.onSearchingMomentTap(_photos[index].id);
      return;
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = Duration(milliseconds: reduced ? 1 : 380);
    _target = page;
    _scroll.animateTo(0, duration: duration, curve: Curves.easeOutCubic);
    if (!reduced) {
      await _pages.animateToPage(
        page,
        duration: duration,
        curve: Curves.easeInOutCubic,
      );
    } else {
      _pages.jumpToPage(page);
    }
    if (!mounted || _target != page) return;
    _target = null;
    _onPage(_pages.page!.round());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final home = widget.home;
    final recent = home.recentMatch;
    final empty = _page == 0 && home.todayPhoto == null;
    final media = MediaQuery.of(context);
    final failed = home.failedSections;
    final showSearching =
        failed.contains(HomeSection.searching) || _photos.isNotEmpty;
    final showRecent =
        failed.contains(HomeSection.recentMatch) ||
        (recent != null && recent.matchId != home.todayPhoto?.match?.matchId);
    final showEmpty =
        !showRecent &&
        _photos.isEmpty &&
        failed.isEmpty &&
        home.todayPhoto == null;
    // 오늘 사진 아래에 보여 줄 것이 없으면(탐색 중인 다른 순간도, 최근 매칭도 없음)
    // 아래가 통째로 비지 않게 오늘 사진이 하단 메뉴 위까지 화면을 채운다.
    final alone = !showSearching && !showRecent && !showEmpty;
    final bottomInset = media.padding.bottom + 22;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: empty ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: DalmRefresh(
        edgeOffset: media.padding.top,
        onRefresh: widget.onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final regular = (media.size.height * .515).clamp(360.0, 580.0);
            final height = alone
                ? math.max(regular, constraints.maxHeight - bottomInset)
                : regular;
            return ListView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: bottomInset),
              children: [
                SizedBox(
                  height: height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PageView.builder(
                        controller: _pages,
                        itemCount: _photos.length + 1,
                        onPageChanged: _onPage,
                        itemBuilder: (context, page) {
                          if (page == 0) {
                            return HomeTodaySection(
                              home: home,
                              viewed: widget.todayMatchViewed,
                              onRetry: widget.onRefresh,
                              onUpload: widget.onPhotoUpload,
                              pendingUpload: widget.pendingUpload,
                              onPendingUploadTap: widget.onPendingUploadTap,
                              onMatch: widget.onMatchTap,
                              onDetail: widget.onSearchingMomentTap,
                            );
                          }
                          final photo = _photos[page - 1];
                          return PreviousPhotoSlide(
                            key: ValueKey(photo.id),
                            photo: photo,
                            onTap: () => widget.onSearchingMomentTap(photo.id),
                          );
                        },
                      ),
                      Positioned(
                        top: media.padding.top + 6,
                        left: 22,
                        right: 16,
                        child: _HeroHeader(
                          dark: empty,
                          unread: widget.hasUnread,
                          onTap: widget.onNotifications,
                        ),
                      ),
                      if (_photos.isNotEmpty)
                        Positioned(
                          bottom: 16,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i <= _photos.length; i++)
                                AnimatedContainer(
                                  duration: Duration(
                                    milliseconds: media.disableAnimations
                                        ? 0
                                        : 220,
                                  ),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  width: i == _page ? 19 : 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: (empty ? Colors.black : Colors.white)
                                        .withValues(
                                          alpha: i == _page ? .96 : .4,
                                        ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (home.failedSections.contains(HomeSection.searching))
                  _SectionRetry(
                    label: l10n.homeSearchingMomentsTitle,
                    onRetry: widget.onRefresh,
                  )
                else if (_photos.length == 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: HomeSearchingMomentSection(
                      moments: _photos,
                      onMomentTap: (_) => _open(0),
                    ),
                  )
                else if (_photos.isNotEmpty)
                  HomeAccordion(
                    photos: _photos,
                    selected: _selected,
                    compact: _page != 0,
                    onAll: widget.onAllMoments,
                    onTap: (index) {
                      if (_page == 0 && index != _selected) {
                        setState(() => _selected = index);
                      } else {
                        _open(index);
                      }
                    },
                  ),
                if (home.failedSections.contains(HomeSection.recentMatch))
                  _SectionRetry(
                    label: l10n.homeRecentMatchSectionLabel,
                    onRetry: widget.onRefresh,
                  )
                else if (recent != null &&
                    recent.matchId != home.todayPhoto?.match?.matchId)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: HomeRecentMatchSection(
                      match: recent,
                      unviewedMatchCount: home.unviewedMatchCount,
                      onTap: () => widget.onMatchTap(recent.matchId),
                    ),
                  )
                else if (showEmpty)
                  const Padding(
                    padding: EdgeInsets.all(22),
                    child: HomeEmptySearchingSection(),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.dark,
    required this.unread,
    required this.onTap,
  });
  final bool dark;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = dark ? const Color(0xff11141b) : Colors.white;
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        DalmWordmark(color: color),
        IconButton(
          onPressed: onTap,
          tooltip: unread
              ? l10n.homeNotificationsUnreadTooltip
              : l10n.homeNotificationsTooltip,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: dark ? .48 : .22),
          ),
          icon: Badge(
            isLabelVisible: unread,
            backgroundColor: const Color(0xffefb84b),
            child: Icon(
              Icons.notifications_none_rounded,
              color: color,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionRetry extends StatelessWidget {
  const _SectionRetry({required this.label, required this.onRetry});

  final String label;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    subtitle: Text(context.l10n.homeSectionLoadFailed),
    trailing: TextButton(
      onPressed: onRetry,
      child: Text(context.l10n.commonRetry),
    ),
    contentPadding: EdgeInsets.zero,
  );
}
