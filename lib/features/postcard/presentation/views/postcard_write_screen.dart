import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_compose_card.dart';
import 'package:flutter/material.dart';

class PostcardWriteScreen extends StatefulWidget {
  const PostcardWriteScreen({
    super.key,
    required this.matchId,
    this.myImage = const NetworkImage('https://picsum.photos/id/1060/800/1000'),
    this.theirImage = const NetworkImage(
      'https://picsum.photos/id/1040/800/1000',
    ),
    this.onSend,
  });

  final String matchId;
  final ImageProvider myImage;
  final ImageProvider theirImage;
  final ValueChanged<String>? onSend;

  @override
  State<PostcardWriteScreen> createState() => _PostcardWriteScreenState();
}

class _PostcardWriteScreenState extends State<PostcardWriteScreen> {
  static const _maxLength = 120;
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _messageController.addListener(_refreshCharacterCount);
  }

  @override
  void dispose() {
    _messageController
      ..removeListener(_refreshCharacterCount)
      ..dispose();
    super.dispose();
  }

  void _refreshCharacterCount() => setState(() {});

  void _send() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;
    widget.onSend?.call(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.primaryAction,
      body: Stack(
        children: [
          const Positioned.fill(child: _PostcardBackgroundDecoration()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
              child: Column(
                children: [
                  _PostcardHeader(
                    onBackPressed: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(height: 16),
                  PostcardComposeCard(
                    myImage: widget.myImage,
                    theirImage: widget.theirImage,
                    controller: _messageController,
                    characterCount: _messageController.text.length,
                    maxLength: _maxLength,
                  ),
                  const SizedBox(height: 24),
                  DalmButton(
                    label: '이 엽서 보내기',
                    onPressed: _send,
                    fontSize: 12,
                    variant: DalmButtonVariant.accent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '엽서는 이 특별한 순간에 단 한 번만 보낼 수 있어요.',
                    textAlign: TextAlign.center,
                    style: DalmTypography.caption.copyWith(
                      fontSize: 9,
                      color: DalmColors.textDisabled,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostcardBackgroundDecoration extends StatelessWidget {
  const _PostcardBackgroundDecoration();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -72,
            child: Container(
              width: 210,
              height: 210,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x08000000),
              ),
            ),
          ),
          Positioned(
            right: -80,
            bottom: 90,
            child: Transform.rotate(
              angle: -0.62,
              child: Container(
                width: 240,
                height: 1,
                color: const Color(0x0FFFFFFF),
              ),
            ),
          ),
          Positioned(
            left: -105,
            bottom: -100,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x0AFFFFFF)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostcardHeader extends StatelessWidget {
  const _PostcardHeader({required this.onBackPressed});

  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconButton(
            onPressed: onBackPressed,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 30, height: 48),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: DalmColors.textInverse,
            ),
            tooltip: '뒤로 가기',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '익명 엽서 쓰기',
              style: DalmTypography.title.copyWith(
                color: DalmColors.textInverse,
              ),
            ),
          ),
          Text(
            '1회만 전달',
            style: DalmTypography.caption.copyWith(
              fontSize: 10,
              color: DalmColors.textDisabled,
            ),
          ),
        ],
      ),
    );
  }
}
