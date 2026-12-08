part of 'home_today_section.dart';

class _SearchingTodayView extends StatelessWidget {
  const _SearchingTodayView({required this.photo, required this.layout});

  final HomeTodayPhoto photo;
  final HomeTodaySectionLayout layout;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: switch (layout) {
        HomeTodaySectionLayout.primary => _PrimarySearchingTodayView(
          photo: photo,
        ),
        HomeTodaySectionLayout.compact => _CompactSearchingTodayView(
          photo: photo,
        ),
      },
    );
  }
}

class _PrimarySearchingTodayView extends StatelessWidget {
  const _PrimarySearchingTodayView({required this.photo});

  final HomeTodayPhoto photo;

  static const double _cardRadius = 10;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeHeadline(
          title: '오늘의 장면을 남겼어요.',
          description: '이제 닮은 시선을 천천히 찾아볼게요.',
        ),
        const SizedBox(height: 24),
        Material(
          color: DalmColors.surface,
          borderRadius: BorderRadius.circular(_cardRadius),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DalmPhotoPair(
                  leftImage: AuthenticatedNetworkImageProvider(photo.imageUrl),
                  status: DalmPhotoPairStatus.searching,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _TodayTimeBadge(registeredAt: photo.registeredAt),
                    const Spacer(),
                    Text(
                      '평행한 순간 매칭 중',
                      style: DalmTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: DalmColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  photo.aiTitle ?? '가장 가까운 장면부터 살펴보고 있어요.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DalmTypography.bodyBold.copyWith(
                    color: DalmColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '오늘부터 7일 동안 닮은 순간을 찾아요.',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactSearchingTodayView extends StatelessWidget {
  const _CompactSearchingTodayView({required this.photo});

  final HomeTodayPhoto photo;

  static const double _cardRadius = 10;
  static const double _cardAspectRatio = 2.05;
  static const double _imageWidthFactor = 0.36;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '오늘의 장면',
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              'SEARCHING',
              style: DalmTypography.caption.copyWith(
                fontSize: 10,
                color: DalmColors.secondaryAction,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: _cardAspectRatio,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Material(
                color: DalmColors.surface,
                borderRadius: BorderRadius.circular(_cardRadius),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: constraints.maxWidth * _imageWidthFactor,
                      child: Image(
                        image: AuthenticatedNetworkImageProvider(
                          photo.imageUrl,
                        ),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const ColoredBox(
                            color: DalmColors.surfaceMuted,
                            child: Center(
                              child: Icon(
                                Icons.image_outlined,
                                color: DalmColors.textDisabled,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              photo.aiTitle ?? '닮은 순간을 찾고 있어요.',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: DalmTypography.serifBody.copyWith(
                                color: DalmColors.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '평행한 순간 매칭 중',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DalmTypography.caption.copyWith(
                                fontSize: 10,
                                color: DalmColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TodayTimeBadge extends StatelessWidget {
  const _TodayTimeBadge({required this.registeredAt});

  final DateTime registeredAt;

  @override
  Widget build(BuildContext context) {
    final localDate = registeredAt.toLocal();
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: DalmColors.primaryAction,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'TODAY $hour:$minute',
        style: DalmTypography.caption.copyWith(
          fontSize: 9,
          height: 1,
          color: DalmColors.textInverse,
        ),
      ),
    );
  }
}
