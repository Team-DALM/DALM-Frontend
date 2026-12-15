import 'package:flutter/material.dart';

import '../../app/theme/dalm_colors.dart';
import '../../l10n/l10n.dart';

enum DalmLoadingLayout {
  home,
  momentList,
  momentDetail,
  matchDetail,
  matchReveal,
  postcardArchive,
  postcardThread,
  postcardWrite,
  profileInsight,
  photoReport,
}

class DalmLoadingSkeleton extends StatelessWidget {
  const DalmLoadingSkeleton(this.layout, {super.key});

  final DalmLoadingLayout layout;

  @override
  Widget build(BuildContext context) {
    final children = switch (layout) {
      DalmLoadingLayout.home => const [
        DalmSkeletonBlock(220, 26),
        DalmSkeletonBlock(174, 12),
        _Photo(1.08),
        DalmSkeletonBlock(110, 18),
        _ListCard(imageWidth: 92, imageHeight: 114),
      ],
      DalmLoadingLayout.momentList => const [
        _ListCard(imageWidth: 92, imageHeight: 115),
        _ListCard(imageWidth: 92, imageHeight: 115),
        _ListCard(imageWidth: 92, imageHeight: 115),
      ],
      // 나의 순간 상세는 먹색 바탕이라 어두운 자리 표시를 쓴다.
      DalmLoadingLayout.momentDetail => const [
        _Photo(.8, dark: true),
        DalmSkeletonBlock(150, 13, dark: true),
        DalmSkeletonBlock(234, 28, dark: true),
        DalmSkeletonBlock(181, 28, dark: true),
        DalmSkeletonBlock(double.infinity, 14, dark: true),
        DalmSkeletonBlock(double.infinity, 98, dark: true),
      ],
      DalmLoadingLayout.matchDetail => const [
        DalmSkeletonBlock(158, 12),
        DalmSkeletonBlock(206, 24),
        DalmSkeletonBlock(249, 24),
        // 두 장을 이어 붙인 사진(4:5 두 장 = 8:5)과 닮은 정도 그래프 자리.
        _Photo(8 / 5),
        DalmSkeletonBlock(151, 18),
        DalmSkeletonBlock(double.infinity, 15),
        Center(child: DalmSkeletonBlock(212, 190)),
      ],
      DalmLoadingLayout.matchReveal => const [
        _PhotoPair(dark: true),
        Center(child: DalmSkeletonBlock(236, 24, dark: true)),
        Center(child: DalmSkeletonBlock(156, 12, dark: true)),
        DalmSkeletonBlock(double.infinity, 52, dark: true),
      ],
      DalmLoadingLayout.postcardArchive => const [
        _ListCard(imageWidth: 62, imageHeight: 77),
        _ListCard(imageWidth: 62, imageHeight: 77),
        _ListCard(imageWidth: 62, imageHeight: 77),
      ],
      DalmLoadingLayout.postcardThread => const [
        // 다 불러온 뒤 사진이 튀지 않게 주고받은 엽서의 사진과 크기를 맞춘다
        // (postcard_photo_pair.dart: 양옆 22, 최대 폭 360, 3:4, 사이 8).
        _PhotoPair(inset: 22, maxWidth: 360, ratio: 3 / 4, gap: 8),
        DalmSkeletonBlock(113, 15),
        DalmSkeletonBlock(91, 12),
        _Envelope(),
        _Envelope(),
        _Envelope(),
      ],
      DalmLoadingLayout.postcardWrite => const [
        DalmSkeletonBlock(173, 24),
        DalmSkeletonBlock(142, 12),
        _Card(height: 340, child: _WritingPaper()),
        DalmSkeletonBlock(double.infinity, 52),
      ],
      DalmLoadingLayout.profileInsight => const [
        DalmSkeletonBlock(125, 10),
        DalmSkeletonBlock(243, 23),
        DalmSkeletonBlock(184, 21),
        _Card(height: 140),
        _Card(height: 110),
        _Card(height: 128),
      ],
      DalmLoadingLayout.photoReport => const [
        _ListCard(imageWidth: 80, imageHeight: 90),
        DalmSkeletonBlock(126, 18),
        _Card(height: 48),
        _Card(height: 48),
        _Card(height: 48),
        _Card(height: 96),
        DalmSkeletonBlock(double.infinity, 52),
      ],
    };

    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.coreLoadingContent,
      child: ExcludeSemantics(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          itemCount: children.length,
          itemBuilder: (_, index) =>
              Align(alignment: Alignment.centerLeft, child: children[index]),
          separatorBuilder: (_, _) => const SizedBox(height: 14),
        ),
      ),
    );
  }
}

class DalmSkeletonBlock extends StatelessWidget {
  const DalmSkeletonBlock(
    this.width,
    this.height, {
    super.key,
    this.dark = false,
  });

  final double width;
  final double height;
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: dark
          ? DalmColors.textInverse.withValues(alpha: .14)
          : DalmColors.border,
      borderRadius: BorderRadius.circular(6),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.height, this.child});

  final double height;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: height,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: DalmColors.surfaceMuted,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

class _Photo extends StatelessWidget {
  const _Photo(this.ratio, {this.dark = false});

  final double ratio;
  final bool dark;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: ratio,
    child: DalmSkeletonBlock(double.infinity, 0, dark: dark),
  );
}

class _PhotoPair extends StatelessWidget {
  const _PhotoPair({
    this.maxWidth = 380,
    this.dark = false,
    this.inset = 0,
    this.ratio = .72,
    this.gap = 12,
  });

  final double maxWidth;
  final bool dark;
  final double inset;
  final double ratio;
  final double gap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: inset),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Row(
          children: [
            Expanded(child: _Photo(ratio, dark: dark)),
            SizedBox(width: gap),
            Expanded(child: _Photo(ratio, dark: dark)),
          ],
        ),
      ),
    ),
  );
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.imageWidth, required this.imageHeight});

  final double imageWidth;
  final double imageHeight;

  @override
  Widget build(BuildContext context) => _Card(
    height: imageHeight + 24,
    child: Row(
      children: [
        DalmSkeletonBlock(imageWidth, imageHeight),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DalmSkeletonBlock(78, 10),
              SizedBox(height: 10),
              DalmSkeletonBlock(132, 14),
              SizedBox(height: 9),
              DalmSkeletonBlock(108, 10),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Envelope extends StatelessWidget {
  const _Envelope();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      DalmSkeletonBlock(8, 8),
      SizedBox(width: 30),
      Expanded(
        child: _Card(
          height: 98,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: DalmSkeletonBlock(96, 12),
          ),
        ),
      ),
      SizedBox(width: 12),
    ],
  );
}

class _WritingPaper extends StatelessWidget {
  const _WritingPaper();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _PhotoPair(maxWidth: 146),
      SizedBox(height: 20),
      DalmSkeletonBlock(double.infinity, 3),
      SizedBox(height: 24),
      DalmSkeletonBlock(double.infinity, 3),
      SizedBox(height: 24),
      DalmSkeletonBlock(double.infinity, 3),
      SizedBox(height: 24),
      DalmSkeletonBlock(double.infinity, 3),
    ],
  );
}
