import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_toggle_switch.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_skeleton_bar.dart';
import 'package:flutter/material.dart';

class ProfileNotificationToggleCard extends StatelessWidget {
  const ProfileNotificationToggleCard({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DalmColors.surfaceMuted,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 15, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: DalmTypography.bodyBold.copyWith(
                      color: DalmColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    description,
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ProfileToggleSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class ProfileNotificationSettingsSkeleton extends StatefulWidget {
  const ProfileNotificationSettingsSkeleton({super.key});

  @override
  State<ProfileNotificationSettingsSkeleton> createState() =>
      _ProfileNotificationSettingsSkeletonState();
}

class _ProfileNotificationSettingsSkeletonState
    extends State<ProfileNotificationSettingsSkeleton>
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
    _opacity = Tween<double>(begin: 0.45, end: 0.85).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      child: AnimatedBuilder(
        animation: _opacity,
        builder: (context, child) {
          return Opacity(opacity: _opacity.value, child: child);
        },
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSkeletonBar(width: 174, height: 10),
            SizedBox(height: 28),
            _NotificationToggleCardSkeleton(),
            SizedBox(height: 10),
            _NotificationToggleCardSkeleton(),
            SizedBox(height: 10),
            _NotificationToggleCardSkeleton(),
            SizedBox(height: 10),
            _NotificationToggleCardSkeleton(),
          ],
        ),
      ),
    );
  }
}

class _NotificationToggleCardSkeleton extends StatelessWidget {
  const _NotificationToggleCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DalmColors.surfaceMuted,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Padding(
        padding: EdgeInsets.fromLTRB(16, 14, 15, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileSkeletonBar(width: 104, height: 12),
                  SizedBox(height: 7),
                  ProfileSkeletonBar(width: 176, height: 8),
                ],
              ),
            ),
            SizedBox(width: 12),
            ProfileSkeletonBar(width: 40, height: 24),
          ],
        ),
      ),
    );
  }
}
