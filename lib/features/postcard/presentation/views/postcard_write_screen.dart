import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/postcard/domain/entities/postcard.dart';
import 'package:dalm/features/postcard/presentation/view_models/postcard_write_view_model.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_compose_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PostcardWriteScreen extends ConsumerStatefulWidget {
  const PostcardWriteScreen({super.key, required this.matchId});

  final String matchId;

  @override
  ConsumerState<PostcardWriteScreen> createState() =>
      _PostcardWriteScreenState();
}

class _PostcardWriteScreenState extends ConsumerState<PostcardWriteScreen> {
  static const _previewMatchId = 'preview';
  static const _maxLength = 200;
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

  Future<void> _send() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    if (widget.matchId == _previewMatchId) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('프리뷰에서는 엽서를 발송하지 않아요.')));
      return;
    }

    final postcard = await ref
        .read(postcardWriteViewModelProvider(widget.matchId).notifier)
        .send(message);

    if (!mounted) return;

    if (postcard != null) {
      Navigator.of(context).pop<Postcard>(postcard);
      return;
    }

    final writeState = ref
        .read(postcardWriteViewModelProvider(widget.matchId))
        .value;
    final errorMessage = writeState?.sendErrorMessage;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            action: SnackBarAction(label: '다시 시도', onPressed: _send),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.matchId == _previewMatchId) {
      return _buildScaffold(
        content: _buildPostcardContent(
          myImage: const AssetImage('assets/images/onboarding_bus_1.png'),
          theirImage: const AssetImage('assets/images/onboarding_bus_2.png'),
          isSending: false,
        ),
      );
    }

    final provider = postcardWriteViewModelProvider(widget.matchId);
    final screenState = ref.watch(provider);

    return _buildScaffold(
      content: screenState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: DalmColors.accentAction),
        ),
        error: (error, stackTrace) => _LoadFailure(
          message: _loadErrorMessage(error),
          onRetry: () => ref.read(provider.notifier).retryLoad(),
        ),
        data: (state) => _buildPostcardContent(
          myImage: AuthenticatedNetworkImageProvider(state.detail.myImageUrl),
          theirImage: AuthenticatedNetworkImageProvider(
            state.detail.partnerImageUrl,
          ),
          isSending: state.isSending,
        ),
      ),
    );
  }

  Widget _buildScaffold({required Widget content}) {
    return Scaffold(
      backgroundColor: DalmColors.primaryAction,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: _PostcardHeader(
                onBackPressed: () => Navigator.maybePop(context),
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Widget _buildPostcardContent({
    required ImageProvider myImage,
    required ImageProvider theirImage,
    required bool isSending,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
      child: Column(
        children: [
          PostcardComposeCard(
            myImage: myImage,
            theirImage: theirImage,
            controller: _messageController,
            characterCount: _messageController.text.length,
            maxLength: _maxLength,
          ),
          const SizedBox(height: 24),
          DalmButton(
            label: '이 엽서 보내기',
            onPressed: _send,
            isLoading: isSending,
            fontSize: 12,
            variant: DalmButtonVariant.accent,
          ),
          const SizedBox(height: 19),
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
    );
  }

  String _loadErrorMessage(Object error) {
    return error.toString().replaceFirst('NetworkException: ', '');
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: DalmColors.textDisabled,
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: DalmTypography.body.copyWith(
                color: DalmColors.textInverse,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              child: DalmButton(
                label: '다시 시도',
                onPressed: onRetry,
                variant: DalmButtonVariant.accent,
              ),
            ),
          ],
        ),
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
