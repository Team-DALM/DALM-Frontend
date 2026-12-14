import 'package:dalm/l10n/l10n.dart';
import 'package:dalm/features/safety/presentation/widgets/safety_row.dart';
import 'package:flutter/material.dart';

class HiddenItemsInfoCard extends StatelessWidget {
  const HiddenItemsInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafetyNote(
      title: l10n.safetyHiddenItemsInfoTitle,
      description: l10n.safetyHiddenItemsInfoDescription,
      helper: l10n.safetyHiddenItemsInfoHelper,
    );
  }
}
