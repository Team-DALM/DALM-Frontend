import 'package:dalm/core/widgets/dalm_photo_frame.dart';
import 'package:dalm/features/onboarding/presentation/widgets/onboarding_page_layout.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class OnboardingFirstPage extends StatelessWidget {
  const OnboardingFirstPage({super.key});

  static const _photoWidth = 274.0;
  static const _photoHeight = 350.0;
  static const _photoBadgeSize = 36.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return OnboardingPageLayout(
      currentDay: 2,
      title: l10n.onboardingFirstTitle,
      description: l10n.onboardingFirstDescription,
      visual: Center(
        child: SizedBox(
          width: _photoWidth,
          height: _photoHeight,
          child: DalmPhotoFrame(
            image: const AssetImage('assets/images/onboarding_bridge.jpg'),
            aspectRatio: _photoWidth / _photoHeight,
            borderRadius: const BorderRadius.all(Radius.circular(4)),
            overlay: Positioned(
              right: 28,
              bottom: 23,
              child: Image.asset(
                'assets/icons/onboarding_today_photo.png',
                width: _photoBadgeSize,
                height: _photoBadgeSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
