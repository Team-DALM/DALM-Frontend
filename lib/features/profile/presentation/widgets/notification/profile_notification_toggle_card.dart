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
    // 카드로 감싸지 않고 아래 줄로만 나눈다.
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: DalmTypography.body.copyWith(
                      color: DalmColors.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: AnimatedBuilder(
        animation: _opacity,
        builder: (context, child) {
          return Opacity(opacity: _opacity.value, child: child);
        },
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NotificationToggleCardSkeleton(),
            _NotificationToggleCardSkeleton(),
            _NotificationToggleCardSkeleton(),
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
    return const DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileSkeletonBar(width: 104, height: 15),
                  SizedBox(height: 8),
                  ProfileSkeletonBar(width: 176, height: 11),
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
