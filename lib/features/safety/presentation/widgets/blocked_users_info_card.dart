import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

class BlockedUsersInfoCard extends StatelessWidget {
  const BlockedUsersInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafetyNote(
      title: l10n.safetyBlockedUsersInfoTitle,
      description: l10n.safetyBlockedUsersInfoDescription,
      helper: l10n.safetyBlockedUsersInfoHelper,
    );
  }
}
