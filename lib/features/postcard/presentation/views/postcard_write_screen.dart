import 'package:flutter/services.dart';
import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/core/widgets/dalm_loading_skeleton.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/features/postcard/domain/entities/postcard.dart';
import 'package:dalm/features/postcard/presentation/view_models/postcard_write_view_model.dart';
import 'package:dalm/features/postcard/presentation/postcard_language.dart';
import 'package:dalm/features/postcard/presentation/widgets/postcard_compose_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dalm/core/widgets/dalm_entrance.dart';

class PostcardWriteScreen extends ConsumerStatefulWidget {
  const PostcardWriteScreen({super.key, required this.matchId});

  final String matchId;

  @override
  ConsumerState<PostcardWriteScreen> createState() =>
      _PostcardWriteScreenState();
}

class _PostcardWriteScreenState extends ConsumerState<PostcardWriteScreen> {
  static const _maxLength = 200;
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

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
            action: SnackBarAction(
              label: context.l10n.commonRetry,
              onPressed: _send,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = postcardWriteViewModelProvider(widget.matchId);
    final screenState = ref.watch(provider);

    return _buildScaffold(
      content: DalmEntrance(
        // 로딩이 끝나 내용이 뜰 때 한 번 더 떠오르게 한다.
        key: ValueKey(screenState.hasValue),
        child: screenState.when(
          loading: () =>
              const DalmLoadingSkeleton(DalmLoadingLayout.postcardWrite),
          error: (error, stackTrace) => _LoadFailure(
            message: _loadErrorMessage(error),
            onRetry: () => ref.read(provider.notifier).retryLoad(),
          ),
          data: (state) => _buildPostcardContent(
            myImage: AuthenticatedNetworkImageProvider(
              state.detail.myImageUrl,
              size: DalmImageSize.medium,
            ),
            theirImage: AuthenticatedNetworkImageProvider(
              state.detail.partnerImageUrl,
              size: DalmImageSize.medium,
            ),
            isSending: state.isSending,
            partnerLanguage: state.detail.partnerLanguage,
          ),
        ),
      ),
    );
  }

  Widget _buildScaffold({required Widget content}) {
    // 앱 바가 없는 화면이라 상태 바 글자색을 직접 정한다.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: DalmColors.background,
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
      ),
    );
  }

  Widget _buildPostcardContent({
    required ImageProvider myImage,
    required ImageProvider theirImage,
    required bool isSending,
    String? partnerLanguage,
  }) {
    final l10n = context.l10n;
    // 상대 언어가 화면 언어와 다를 때만, 번역돼 전해진다는 것을 알린다.
    final translatedInto = partnerLanguage == l10n.localeName
        ? null
        : postcardLanguageName(l10n, partnerLanguage);
    return DalmFixedActions(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
        child: Column(
          children: [
            PostcardComposeCard(
              myImage: myImage,
              theirImage: theirImage,
              controller: _messageController,
              maxLength: _maxLength,
            ),
          ],
        ),
      ),
      actions: [
        DalmButton(
          label: context.l10n.postcardWriteSend,
          onPressed: _send,
          isLoading: isSending,
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.postcardWriteTurnNotice,
          textAlign: TextAlign.center,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
        // 본문을 쓰는 동안에도 보이도록 스크롤되지 않는 아래 영역에 둔다.
        if (translatedInto != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.postcardWriteTranslationHint(translatedInto),
            textAlign: TextAlign.center,
            style: DalmTypography.caption.copyWith(
              color: DalmColors.textSecondary,
            ),
          ),
        ],
      ],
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
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              child: DalmButton(
                label: context.l10n.commonRetry,
                onPressed: onRetry,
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
              color: DalmColors.textPrimary,
            ),
            tooltip: context.l10n.commonBack,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.commonWritePostcard,
              style: DalmTypography.title.copyWith(
                color: DalmColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
