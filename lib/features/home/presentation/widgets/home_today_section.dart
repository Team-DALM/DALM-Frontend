import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';
import '../../../../core/widgets/dalm_photo_pair.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../domain/entities/home_today_photo.dart';
import 'home_headline.dart';

part 'home_today_empty.dart';
part 'home_today_validating.dart';
part 'home_today_rejected.dart';
part 'home_today_searching.dart';
part 'home_today_matched.dart';

enum HomeTodaySectionLayout { primary, compact }

class HomeTodaySection extends StatelessWidget {
  const HomeTodaySection({
    super.key,
    required this.canRegister,
    this.matchViewed = false,
    required this.photo,
    required this.layout,
    required this.onPhotoUpload,
    required this.onMatchTap,
  });

  final bool canRegister;
  final HomeTodayPhoto? photo;
  final HomeTodaySectionLayout layout;

  final bool matchViewed;
  final VoidCallback onPhotoUpload;
  final ValueChanged<String> onMatchTap;

  @override
  Widget build(BuildContext context) {
    final currentPhoto = photo;

    if (currentPhoto == null) {
      return _EmptyTodayView(
        canRegister: canRegister,
        layout: layout,
        onPhotoUpload: onPhotoUpload,
      );
    }

    return switch (currentPhoto.status) {
      HomeTodayPhotoStatus.validating => _ValidatingTodayView(
        photo: currentPhoto,
        layout: layout,
      ),
      HomeTodayPhotoStatus.rejected => _RejectedTodayView(
        photo: currentPhoto,
        layout: layout,
        onPhotoUpload: onPhotoUpload,
      ),
      HomeTodayPhotoStatus.searching => _SearchingTodayView(
        photo: currentPhoto,
        layout: layout,
      ),
      HomeTodayPhotoStatus.matched => _MatchedTodayView(
        photo: currentPhoto,
        isViewed: matchViewed,
        layout: layout,
        onTap: () {
          onMatchTap(currentPhoto.match!.matchId);
        },
      ),
    };
  }
}
