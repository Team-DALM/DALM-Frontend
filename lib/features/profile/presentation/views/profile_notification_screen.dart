import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/moment/domain/entities/moment_management.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_management_view_model.dart';
import 'package:dalm/features/profile/presentation/widgets/notification/profile_notification_toggle_card.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileNotificationScreen extends ConsumerStatefulWidget {
  const ProfileNotificationScreen({super.key});

  @override
  ConsumerState<ProfileNotificationScreen> createState() =>
      _ProfileNotificationScreenState();
}

class _ProfileNotificationScreenState
    extends ConsumerState<ProfileNotificationScreen> {
  final Set<NotificationSetting> _saving = {};

  Future<void> _setSetting(NotificationSetting setting, bool enabled) async {
    if (_saving.contains(setting)) return;
    setState(() => _saving.add(setting));
    try {
      await ref
          .read(searchNotificationSettingsProvider.notifier)
          .setSetting(setting, enabled);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileNotificationSaveFailed)),
      );
    } finally {
      if (mounted) setState(() => _saving.remove(setting));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(searchNotificationSettingsProvider);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: l10n.profileNotificationTitle,
        showBackButton: true,
        dividerIndent: 20,
        titleStyle: DalmTypography.bodyBold.copyWith(
          color: DalmColors.textPrimary,
          fontSize: 14,
        ),
      ),
      body: settings.when(
        loading: () => const ProfileNotificationSettingsSkeleton(),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(searchNotificationSettingsProvider),
            child: Text(l10n.profileNotificationLoadFailedRetry),
          ),
        ),
        data: (settings) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileNotificationToggleCard(
                title: l10n.profileNotificationValidationTitle,
                description: l10n.profileNotificationValidationDescription,
                value: settings.validationEnabled,
                onChanged: _saving.contains(NotificationSetting.dailyRecord)
                    ? null
                    : (value) =>
                          _setSetting(NotificationSetting.dailyRecord, value),
              ),
              ProfileNotificationToggleCard(
                title: l10n.profileNotificationMatchTitle,
                description: l10n.profileNotificationMatchDescription,
                value: settings.matchEnabled,
                onChanged: _saving.contains(NotificationSetting.match)
                    ? null
                    : (value) => _setSetting(NotificationSetting.match, value),
              ),
              ProfileNotificationToggleCard(
                title: l10n.profileNotificationPostcardTitle,
                description: l10n.profileNotificationPostcardDescription,
                value: settings.postcardEnabled,
                onChanged: _saving.contains(NotificationSetting.postcard)
                    ? null
                    : (value) =>
                          _setSetting(NotificationSetting.postcard, value),
              ),
              ProfileNotificationToggleCard(
                title: l10n.profileNotificationSearchExpiredTitle,
                description: l10n.profileNotificationSearchExpiredDescription,
                value: settings.searchExpiredEnabled,
                onChanged: _saving.contains(NotificationSetting.searchExpired)
                    ? null
                    : (value) =>
                          _setSetting(NotificationSetting.searchExpired, value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
