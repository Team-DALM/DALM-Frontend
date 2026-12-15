import 'package:dalm/core/widgets/dalm_overlapping_photos.dart';
import 'package:dalm/features/onboarding/presentation/widgets/onboarding_page_layout.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class OnboardingSecondPage extends StatelessWidget {
  const OnboardingSecondPage({super.key});

  static const _photoWidth = 218.0;
  static const _photoHeight = 290.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return OnboardingPageLayout(
      currentDay: 5,
      title: l10n.onboardingSecondTitle,
      description: l10n.onboardingSecondDescription,
      visual: Padding(
        padding: const EdgeInsets.only(left: 52),
        child: Align(
          alignment: Alignment.topLeft,
          child: DalmOverlappingPhotos(
            firstImage: const AssetImage('assets/images/onboarding_bridge.jpg'),
            secondImage: const AssetImage(
              'assets/images/onboarding_river_bridge.jpg',
            ),
            photoWidth: OnboardingSecondPage._photoWidth,
            photoHeight: OnboardingSecondPage._photoHeight,
            horizontalOffset: 85,
            verticalOffset: 43,
            firstLabel: l10n.commonToday,
            secondLabel: l10n.onboardingSecondWithinSevenDays,
          ),
        ),
      ),
    );
  }
}
