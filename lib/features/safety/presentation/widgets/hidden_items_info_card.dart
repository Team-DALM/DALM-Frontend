import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

class HiddenItemsInfoCard extends StatelessWidget {
  const HiddenItemsInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafetyNote(
      title: '다시 표시하면 어떻게 되나요?',
      description: '상대 사진과 서로의 결과가 발견 목록에 다시 나타나요.',
      helper: '상대방에게는 아무 알림도 전달되지 않아요.',
    );
  }
}
