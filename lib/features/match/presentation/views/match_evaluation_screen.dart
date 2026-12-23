import 'package:dalm/core/widgets/dalm_fixed_actions.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_pair.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/presentation/routes/match_management.dart';
import 'package:dalm/features/match/presentation/view_models/match_evaluation_view_model.dart';
import 'package:dalm/features/match/presentation/widgets/match_evaluation_option_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MatchEvaluationScreen extends ConsumerStatefulWidget {
  const MatchEvaluationScreen({
    super.key,
    required this.matchId,
    this.onSubmit,
    required this.onReport,
  });

  final String matchId;
  final ValueChanged<MatchEvaluationOption>? onSubmit;
  final VoidCallback onReport;

  @override
  ConsumerState<MatchEvaluationScreen> createState() =>
      _MatchEvaluationScreenState();
}

class _MatchEvaluationScreenState extends ConsumerState<MatchEvaluationScreen> {
  MatchEvaluationOption? _selectedOption;
  bool _isSubmitting = false;

  Future<void> _submit() async {
    final option = _selectedOption;
    if (option == null || _isSubmitting) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(setMatchRatingProvider)(widget.matchId, option.apiValue);
      if (!mounted) return;
      widget.onSubmit?.call(option);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.matchEvaluationSaved)),
        );
      // 평가를 시작한 화면으로 돌아간다. 돌아갈 화면이 없을 때만 홈으로 보낸다.
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.home);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _errorMessage(error, context.l10n.matchEvaluationSaveFailed),
            ),
          ),
        );
    }
  }

  String _errorMessage(Object error, String fallback) {
    return error is NetworkException ? error.message : fallback;
  }

  @override
  Widget build(BuildContext context) {
    final provider = matchEvaluationViewModelProvider(widget.matchId);
    final detailState = ref.watch(provider);

    return _buildScaffold(
      body: detailState.when(
        loading: () => const _MatchEvaluationSkeleton(),
        error: (error, stackTrace) => _MatchEvaluationLoadFailure(
          message: _errorMessage(error, context.l10n.matchEvaluationLoadFailed),
          onRetry: () => ref.invalidate(provider),
        ),
        data: (detail) => _buildEvaluationContent(
          myImage: AuthenticatedNetworkImageProvider(
            detail.myImageUrl,
            size: DalmImageSize.medium,
          ),
          theirImage: AuthenticatedNetworkImageProvider(
            detail.partnerImageUrl,
            size: DalmImageSize.medium,
          ),
          partnerNickname:
              detail.partner?.nickname ??
              context.l10n.matchEvaluationAnonymousUser,
        ),
      ),
    );
  }

  Widget _buildScaffold({required Widget body}) {
    // 보내는 동안 나가면 응답 뒤에 엉뚱한 화면이 닫히므로 잠시 막는다.
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: DalmColors.background,
        appBar: DalmAppBar(
          title: context.l10n.matchEvaluationTitle,
          showBackButton: true,
          leadingWidth: 44,
          dividerIndent: 20,
          onMorePressed: () => _isSubmitting
              ? null
              : openMatchManagement(
                  context,
                  ref,
                  matchId: widget.matchId,
                  partner: ref
                      .read(matchEvaluationViewModelProvider(widget.matchId))
                      .value
                      ?.partner,
                  onReportPhoto: widget.onReport,
                ),
        ),
        body: SafeArea(top: false, child: body),
      ),
    );
  }

  Widget _buildEvaluationContent({
    required ImageProvider myImage,
    required ImageProvider theirImage,
    required String partnerNickname,
  }) {
    final l10n = context.l10n;
    return DalmFixedActions(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                Expanded(child: _PhotoCaption(l10n.commonMyScene)),
                const SizedBox(width: 42),
                Expanded(child: _PhotoCaption(partnerNickname)),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              l10n.matchEvaluationQuestion,
              style: DalmTypography.title.copyWith(
                fontSize: 18,
                height: 1.35,
                color: DalmColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.matchEvaluationPurpose,
              style: DalmTypography.caption.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: DalmColors.border),
            ...MatchEvaluationOption.values.map(
              (option) => MatchEvaluationOptionCard(
                option: option,
                isSelected: _selectedOption == option,
                onTap: () => setState(() => _selectedOption = option),
              ),
            ),
          ],
        ),
      ),
      actions: [
        DalmButton(
          label: _isSubmitting
              ? l10n.matchEvaluationSubmitting
              : l10n.matchEvaluationSubmit,
          onPressed: _selectedOption == null || _isSubmitting ? null : _submit,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.matchEvaluationPrivateNotice,
          textAlign: TextAlign.center,
          style: DalmTypography.caption.copyWith(
            color: DalmColors.textSecondary,
          ),
        ),
      ],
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
            Text(
              message,
              textAlign: TextAlign.center,
              style: DalmTypography.body.copyWith(
                fontSize: 15,
                color: DalmColors.textSecondary,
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
      style: DalmTypography.caption.copyWith(color: DalmColors.textSecondary),
    );
  }
}

class _MatchEvaluationSkeleton extends StatefulWidget {
  const _MatchEvaluationSkeleton();

  @override
  State<_MatchEvaluationSkeleton> createState() =>
      _MatchEvaluationSkeletonState();
}

class _MatchEvaluationSkeletonState extends State<_MatchEvaluationSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.4,
      end: 0.8,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: FadeTransition(
        opacity: _opacity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 4 / 5,
                    child: _SkeletonBlock(radius: 8),
                  ),
                ),
                SizedBox(width: 42),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 4 / 5,
                    child: _SkeletonBlock(radius: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            const Row(
              children: [
                Expanded(
                  child: Center(child: _SkeletonBlock(width: 52, height: 12)),
                ),
                SizedBox(width: 42),
                Expanded(
                  child: Center(child: _SkeletonBlock(width: 68, height: 12)),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SkeletonBlock(width: 200, height: 20),
            const SizedBox(height: 8),
            const _SkeletonBlock(width: 220, height: 12),
            const SizedBox(height: 12),
            const Divider(height: 1, color: DalmColors.border),
            ...List.generate(
              MatchEvaluationOption.values.length,
              (index) => const _EvaluationOptionSkeleton(),
            ),
          ],
        ),
      ),
    );
  }
}

class _EvaluationOptionSkeleton extends StatelessWidget {
  const _EvaluationOptionSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: const Row(
        children: [
          _SkeletonBlock(width: 20, height: 20, radius: 10),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SkeletonBlock(width: 92, height: 15),
              SizedBox(height: 8),
              _SkeletonBlock(width: 174, height: 12),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({this.width, this.height, this.radius = 4});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: DalmColors.border,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
