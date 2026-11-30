import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_button.dart';
import 'package:dalm/core/widgets/dalm_photo_pair.dart';
import 'package:dalm/features/match/presentation/widgets/match_evaluation_option_card.dart';
import 'package:flutter/material.dart';

class MatchEvaluationScreen extends StatefulWidget {
  const MatchEvaluationScreen({
    super.key,
    required this.matchId,
    this.myImage = const NetworkImage('https://picsum.photos/id/1060/800/1000'),
    this.theirImage = const NetworkImage(
      'https://picsum.photos/id/1040/800/1000',
    ),
    this.onSubmit,
  });

  final String matchId;
  final ImageProvider myImage;
  final ImageProvider theirImage;
  final ValueChanged<MatchEvaluationOption>? onSubmit;

  @override
  State<MatchEvaluationScreen> createState() => _MatchEvaluationScreenState();
}

class _MatchEvaluationScreenState extends State<MatchEvaluationScreen> {
  MatchEvaluationOption? _selectedOption;

  void _submit() {
    final option = _selectedOption;
    if (option == null) return;
    widget.onSubmit?.call(option);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(
        title: '매칭 평가',
        showBackButton: true,
        leadingWidth: 44,
        dividerIndent: 20,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          child: Column(
            children: [
              DalmPhotoPair(
                leftImage: widget.myImage,
                rightImage: widget.theirImage,
                status: DalmPhotoPairStatus.revealed,
                imageAspectRatio: 4 / 5,
                gap: 42,
                connectorWidth: 42,
              ),
              const SizedBox(height: 9),
              const Row(
                children: [
                  Expanded(child: _PhotoCaption('나의 장면')),
                  SizedBox(width: 42),
                  Expanded(child: _PhotoCaption('평범한 여행자 41')),
                ],
              ),
              const SizedBox(height: 13),
              Text(
                '두 장면이 얼마나 닮았나요?',
                style: DalmTypography.serifHeadline.copyWith(
                  color: DalmColors.textInk,
                  fontSize: 22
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
