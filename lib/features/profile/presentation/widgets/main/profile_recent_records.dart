import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/features/moment/domain/entities/moment_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileRecentRecords extends StatelessWidget {
  const ProfileRecentRecords({
    super.key,
    required this.moments,
    required this.totalCount,
    required this.onRetry,
    required this.onViewAll,
  });

  final AsyncValue<MomentPage> moments;
  final int? totalCount;
  final VoidCallback onRetry;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '이번 달 기록',
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textPrimary,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            InkWell(
              key: const Key('profile-view-all-moments'),
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                child: Text(
                  '전체 보기',
                  style: DalmTypography.caption.copyWith(
                    color: DalmColors.secondaryAction,
                    fontSize: 9,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        moments.when(
          loading: () => const _LoadingRecords(),
          error: (error, stackTrace) => Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onRetry,
              child: const Text('이번 달 기록을 불러오지 못했어요. 다시 시도'),
            ),
          ),
          data: (page) {
            if (page.items.isEmpty) {
              return Text(
                '이번 달에 남긴 기록이 아직 없어요.',
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                  fontSize: 9,
                ),
              );
            }
            final photos = page.items.take(4).toList(growable: false);
            final remaining =
                ((totalCount ?? page.items.length) - photos.length)
                    .clamp(0, 9999)
                    .toInt();
            return LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = (constraints.maxWidth - 32) / 5;
                return Row(
                  children: [
                    for (final photo in photos) ...[
                      SizedBox(
                        width: itemWidth,
                        child: AspectRatio(
                          aspectRatio: 0.78,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Image(
                              image: AuthenticatedNetworkImageProvider(
                                photo.imageUrl,
                              ),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const ColoredBox(
                                    color: DalmColors.surfaceMuted,
                                    child: Icon(Icons.broken_image_outlined),
                                  ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (remaining > 0)
                      SizedBox(
                        width: itemWidth,
                        child: _MoreRecords(count: remaining, onTap: onViewAll),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _MoreRecords extends StatelessWidget {
  const _MoreRecords({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DalmColors.surfaceMuted,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: AspectRatio(
          aspectRatio: 0.78,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '+$count',
                style: DalmTypography.body.copyWith(
                  color: DalmColors.secondaryAction,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '더보기',
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textSecondary,
                  fontSize: 8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingRecords extends StatelessWidget {
  const _LoadingRecords();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        5,
        (index) => Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 4 ? 0 : 8),
            child: const AspectRatio(
              aspectRatio: 0.78,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: DalmColors.surfaceMuted,
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
