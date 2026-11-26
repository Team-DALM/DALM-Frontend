import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/safety/presentation/widgets/hidden_items_info_card.dart';
import 'package:dalm/features/safety/presentation/widgets/hidden_letter_card.dart';
import 'package:dalm/features/safety/presentation/widgets/hidden_postcard_card.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_category_tabs.dart';
import 'package:flutter/material.dart';

class HiddenItemsScreen extends StatefulWidget {
  const HiddenItemsScreen({
    super.key,
    this.items = _previewItems,
    this.letters = _previewLetters,
    this.momentCount = 2,
    this.onManage,
    this.onRestore,
  });

  final List<HiddenPostcardItem> items;
  final List<HiddenLetterItem> letters;
  final int momentCount;
  final VoidCallback? onManage;
  final ValueChanged<HiddenPostcardItem>? onRestore;

  static const _previewItems = [
    HiddenPostcardItem(
      id: 'hidden-1',
      image: NetworkImage('https://picsum.photos/id/1056/800/1000'),
      hiddenAt: '8월 6일 · 18:42',
      title: '서로 다른 저녁에서 만난 같은 빛',
      description: '평범한 여행자 41의 사진을 숨겼어요.',
    ),
    HiddenPostcardItem(
      id: 'hidden-2',
      image: NetworkImage('https://picsum.photos/id/1011/800/1000'),
      hiddenAt: '8월 3일 · 21:17',
      title: '비가 그친 골목의 붉은 시선',
      description: '평범한 여행자 07의 사진을 숨겼어요.',
    ),
  ];

  static const _previewLetters = [
    HiddenLetterItem(
      id: 'letter-1',
      image: NetworkImage('https://picsum.photos/id/1056/800/1000'),
      hiddenAt: '8월 6일',
      direction: '받은 엽서',
      message: '스브러워',
      showAnonymousBadge: true,
    ),
    HiddenLetterItem(
      id: 'letter-2',
      image: NetworkImage('https://picsum.photos/id/1060/800/1000'),
      hiddenAt: '8월 1일',
      direction: '보낸 엽서',
      message: '사진 존나 못찍었는데\n이게 매칭되노',
    ),
  ];

  @override
  State<HiddenItemsScreen> createState() => _HiddenItemsScreenState();
}

class _HiddenItemsScreenState extends State<HiddenItemsScreen> {
  int _selectedTab = 0;
  late final List<HiddenPostcardItem> _items;
  late final List<HiddenLetterItem> _letters;

  @override
  void initState() {
    super.initState();
    _items = [...widget.items];
    _letters = [...widget.letters];
  }

  void _restoreLetter(HiddenLetterItem item) {
    setState(
      () => _letters.removeWhere((candidate) => candidate.id == item.id),
    );
  }

  void _restore(HiddenPostcardItem item) {
    setState(() => _items.removeWhere((candidate) => candidate.id == item.id));
    widget.onRestore?.call(item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '숨긴 항목',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        actionLabel: '관리',
        onActionPressed: widget.onManage ?? () {},
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SafetyCategoryTabs(
                selectedIndex: _selectedTab,
                onSelected: (index) => setState(() => _selectedTab = index),
                momentCount: widget.momentCount,
                postcardCount: _letters.length,
              ),
              const SizedBox(height: 4),
              Text(
                _selectedTab == 0
                    ? '숨긴 순간은 다른 목록에 나타나지 않으며 언제든 되돌릴 수 있어요.'
                    : '숨긴 엽서는 엽서함에서 보이지 않지만 삭제되지 않아요.',
                style: DalmTypography.caption.copyWith(
                  fontSize: 9,
                  color: DalmColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              if (_selectedTab == 0)
                ..._items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: HiddenPostcardCard(
                      item: item,
                      onRestore: () => _restore(item),
                    ),
                  ),
                )
              else
                ..._letters.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: HiddenLetterCard(
                      item: item,
                      onRestore: () => _restoreLetter(item),
                    ),
                  ),
                ),
              const SizedBox(height: 28),
              if (_selectedTab == 0)
                const HiddenItemsInfoCard()
              else
                const _PostcardRestoreNotice(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostcardRestoreNotice extends StatelessWidget {
  const _PostcardRestoreNotice();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '완전히 삭제하려면 엽서를 다시 표시한 뒤 삭제 메뉴를 이용해주세요.',
        textAlign: TextAlign.center,
        style: DalmTypography.caption.copyWith(
          fontSize: 9,
          color: DalmColors.textSecondary,
        ),
      ),
    );
  }
}
