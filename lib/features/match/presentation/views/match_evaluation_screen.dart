import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_pair.dart';
import 'package:dalm/features/match/presentation/view_models/match_evaluation_view_model.dart';
import 'package:dalm/features/match/presentation/widgets/match_evaluation_option_card.dart';
import 'package:dalm/features/match/presentation/widgets/match_management_bottom_sheet.dart';
import 'package:dalm/features/safety/presentation/view_models/block_user_view_model.dart';
import 'package:dalm/features/safety/presentation/widgets/block_user_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MatchEvaluationScreen extends ConsumerStatefulWidget {
  const MatchEvaluationScreen({
    super.key,
    required this.matchId,
    this.onSubmit,
    this.onReport,
  });

  final String matchId;
  final ValueChanged<MatchEvaluationOption>? onSubmit;
  final VoidCallback? onReport;

  @override
  ConsumerState<MatchEvaluationScreen> createState() =>
      _MatchEvaluationScreenState();
}

class _MatchEvaluationScreenState extends ConsumerState<MatchEvaluationScreen> {
  static const _previewMatchId = 'preview';
  MatchEvaluationOption? _selectedOption;

  void _submit() {
    final option = _selectedOption;
    if (option == null) return;
    widget.onSubmit?.call(option);
    context.go(AppRoutes.home);
  }

  void _showBlockDialog() {
    final String? partnerUserId;
    if (widget.matchId == _previewMatchId) {
      partnerUserId = _previewMatchId;
    } else {
      final detailState = ref.read(
        matchEvaluationViewModelProvider(widget.matchId),
      );
      partnerUserId = detailState.value?.partner?.id;
    }

    if (partnerUserId == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('차단할 사용자 정보를 찾을 수 없어요.')));
      return;
    }

    BlockUserDialog.show(
      context,
      onBlock: () => _blockUser(partnerUserId),
    );
  }

  Future<void> _blockUser(String userId) async {
    if (widget.matchId == _previewMatchId) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('프리뷰에서는 사용자를 차단하지 않아요.')));
      return;
    }

    final succeeded = await ref
        .read(blockUserViewModelProvider.notifier)
        .block(userId);

    if (!mounted) return;

    if (succeeded) {
      context.go(AppRoutes.moments);
      return;
    }

    final message = ref.read(blockUserViewModelProvider).errorMessage ??
        '사용자를 차단하지 못했어요.';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(blockUserViewModelProvider);

    if (widget.matchId == _previewMatchId) {
      return _buildScaffold(
        body: _buildEvaluationContent(
          myImage: const AssetImage('assets/images/onboarding_bus_1.png'),
          theirImage: const AssetImage('assets/images/onboarding_bus_2.png'),
          partnerNickname: '평범한 여행자 41',
        ),
      );
    }

    final provider = matchEvaluationViewModelProvider(widget.matchId);
    final detailState = ref.watch(provider);

    return _buildScaffold(
      body: detailState.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: DalmColors.primaryAction),
        ),
        error: (error, stackTrace) => _MatchEvaluationLoadFailure(
          message: error.toString().replaceFirst('NetworkException: ', ''),
          onRetry: () => ref.invalidate(provider),
        ),
        data: (detail) => _buildEvaluationContent(
          myImage: AuthenticatedNetworkImageProvider(detail.myImageUrl),
          theirImage: AuthenticatedNetworkImageProvider(detail.partnerImageUrl),
          partnerNickname: detail.partner?.nickname ?? '익명 사용자',
        ),
      ),
    );
  }

  Widget _buildScaffold({required Widget body}) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '매칭 평가',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
        onMorePressed: () {
          showMatchManagementBottomSheet(
            context,
            onSaveToPostcards: () {},
            onHide: () {},
            onReport: widget.onReport ?? () {},
            onBlock: _showBlockDialog,
          );
        },
      ),
      body: SafeArea(top: false, child: body),
    );
  }

  Widget _buildEvaluationContent({
    required ImageProvider myImage,
    required ImageProvider theirImage,
    required String partnerNickname,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      child: Column(
        children: [
          DalmPhotoPair(
            leftImage: myImage,
            rightImage: theirImage,
            status: DalmPhotoPairStatus.revealed,
            imageAspectRatio: 4 / 5,
            gap: 42,
            connectorWidth: 42,
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Expanded(child: _PhotoCaption('나의 장면')),
              const SizedBox(width: 42),
              Expanded(child: _PhotoCaption(partnerNickname)),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            '두 장면이 얼마나 닮았나요?',
            style: DalmTypography.serifHeadline.copyWith(
              color: DalmColors.textInk,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '평가는 다음 매칭을 더 잘 찾는 데 사용돼요.',
            style: DalmTypography.caption.copyWith(
              fontSize: 10,
              color: DalmColors.textSecondary,
            ),
          ),
          const SizedBox(height: 34),
          ...MatchEvaluationOption.values.map(
            (option) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MatchEvaluationOptionCard(
                option: option,
                isSelected: _selectedOption == option,
                onTap: () => setState(() => _selectedOption = option),
              ),
            ),
          ),
          const SizedBox(height: 32),
          DalmButton(
            label: '평가 보내기',
            onPressed: _selectedOption == null ? null : _submit,
            fontSize: 12,
          ),
          const SizedBox(height: 23),
          Text(
            '상대방에게는 평가 내용이 공개되지 않아요.',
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
}

class _MatchEvaluationLoadFailure extends StatelessWidget {
  const _MatchEvaluationLoadFailure({
    required this.message,
    required this.onRetry,
  });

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
              size: 32,
              color: DalmColors.textDisabled,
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
              child: DalmButton(label: '다시 시도', onPressed: onRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoCaption extends StatelessWidget {
  const _PhotoCaption(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: DalmTypography.caption.copyWith(
        fontSize: 9,
        color: DalmColors.textSecondary,
      ),
    );
  }
}
