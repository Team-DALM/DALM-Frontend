import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/profile/domain/entities/profile_login_provider.dart';
import 'package:dalm/features/profile/presentation/widgets/shared/profile_skeleton_bar.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

class ProfileLoginCard extends StatelessWidget {
  const ProfileLoginCard({super.key, required this.provider});

  final ProfileLoginProvider provider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // 카드로 감싸지 않고 아래 줄로만 나눈다.
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            _ProviderIcon(provider),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider == ProfileLoginProvider.apple
                        ? l10n.profileLoginAppleAccount
                        : l10n.profileLoginKakaoAccount,
                    style: DalmTypography.body.copyWith(
                      color: DalmColors.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.profileLoginEmailPrivate,
                    style: DalmTypography.caption.copyWith(
                      color: DalmColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              l10n.profileLoginConnected,
              style: DalmTypography.body.copyWith(
                color: DalmColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileLoginCardSkeleton extends StatefulWidget {
  const ProfileLoginCardSkeleton({super.key});

  @override
  State<ProfileLoginCardSkeleton> createState() =>
      _ProfileLoginCardSkeletonState();
}

class _ProfileLoginCardSkeletonState extends State<ProfileLoginCardSkeleton>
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
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DalmColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: AnimatedBuilder(
          animation: _opacity,
          builder: (context, child) {
            return Opacity(opacity: _opacity.value, child: child);
          },
          child: const Row(
            children: [
              SizedBox.square(
                dimension: 38,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: DalmColors.border,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileSkeletonBar(width: 76, height: 15),
                    SizedBox(height: 8),
                    ProfileSkeletonBar(width: 166, height: 11),
                  ],
                ),
              ),
              ProfileSkeletonBar(width: 34, height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProviderIcon extends StatelessWidget {
  const _ProviderIcon(this.provider);

  final ProfileLoginProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider == ProfileLoginProvider.apple) {
      return const SizedBox.square(
        dimension: 38,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.apple, color: Colors.white, size: 24),
        ),
      );
    }

    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: DalmColors.kakao,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Image.asset('assets/icons/login_kakao.png', width: 21, height: 21),
    );
  }
}
