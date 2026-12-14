import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

class BlockedUsersInfoCard extends StatelessWidget {
  const BlockedUsersInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafetyNote(
      title: '차단을 해제하면 어떻게 되나요?',
      description: '앞으로 다시 매칭될 수 있지만 이전 사진과 엽서는 자동 복원되지 않아요.',
      helper: '차단 해제 사실은 상대방에게 알려지지 않아요.',
    );
  }
}
