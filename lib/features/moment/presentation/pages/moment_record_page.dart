import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';
import '../view_models/moment_list_view_model.dart';

const _sections = {
  MomentStatus.searching: '탐색 중',
  MomentStatus.matched: '발견',
  MomentStatus.expired: '지나간 순간',
};

class MomentRecordPage extends ConsumerWidget {
  const MomentRecordPage({super.key, required this.onOpen, this.onBack});

  final ValueChanged<MomentSummary> onOpen;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '나의 기록',
        showBackButton: true,
        onBackPressed: onBack,
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => Future.wait([
            for (final status in _sections.keys)
              ref.read(momentListViewModelProvider(status).notifier).refresh(),
          ]),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              const Text('내가 남긴 장면들', style: DalmTypography.serifHeadline),
              for (final section in _sections.entries)
                _RecordSection(
                  status: section.key,
                  title: section.value,
                  onOpen: onOpen,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordSection extends ConsumerWidget {
  const _RecordSection({
    required this.status,
    required this.title,
    required this.onOpen,
  });

  final MomentStatus status;
  final String title;
  final ValueChanged<MomentSummary> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = momentListViewModelProvider(status);
    final state = ref.watch(provider);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: DalmTypography.title),
          const SizedBox(height: 12),
          state.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => TextButton(
              onPressed: () => ref.read(provider.notifier).refresh(),
              child: const Text('불러오지 못했어요. 다시 시도'),
            ),
            data: (list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (list.items.isEmpty)
                  Text(
                    '아직 기록이 없어요.',
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
                    ),
                  ),
                for (final moment in list.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _RecordCard(
                      moment: moment,
                      onTap: () => onOpen(moment),
                    ),
                  ),
                if (list.hasNext)
                  TextButton(
                    onPressed: list.isLoadingMore
                        ? null
                        : () async {
                            try {
                              await ref.read(provider.notifier).loadMore();
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('다음 기록을 불러오지 못했어요.'),
                                  ),
                                );
                              }
                            }
                          },
                    child: Text(list.isLoadingMore ? '불러오는 중…' : '기록 더 보기'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.moment, required this.onTap});

  final MomentSummary moment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = moment.registeredAt.toLocal();
    return Material(
      color: DalmColors.surface,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: SizedBox(
          width: 40,
          child: DalmPhotoFrame(
            image: AuthenticatedNetworkImageProvider(moment.imageUrl),
            excludeFromSemantics: true,
          ),
        ),
        title: Text(
          moment.aiTitle ?? '내가 남긴 사진',
          style: DalmTypography.bodyBold,
        ),
        subtitle: Text(
          '${date.year}. ${date.month}. ${date.day}.',
          style: DalmTypography.caption,
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: DalmColors.textSecondary,
        ),
        onTap: onTap,
      ),
    );
  }
}
