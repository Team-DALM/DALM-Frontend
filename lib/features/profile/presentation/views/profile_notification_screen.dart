import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/moment/domain/entities/moment_management.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_management_view_model.dart';
import 'package:dalm/features/profile/presentation/widgets/notification/profile_notification_toggle_card.dart';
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
        const SnackBar(content: Text('알림 설정을 저장하지 못했어요. 다시 시도해주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving.remove(setting));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(searchNotificationSettingsProvider);

    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: DalmAppBar(
        title: '알림 설정',
        showBackButton: true,
        dividerIndent: 20,
        titleStyle: DalmTypography.bodyBold.copyWith(
          color: DalmColors.textPrimary,
          fontSize: 14,
        ),
      ),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(searchNotificationSettingsProvider),
            child: const Text('알림 설정을 불러오지 못했어요. 다시 시도'),
          ),
        ),
        data: (settings) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '필요한 순간에만 조용히 알려드릴게요.',
                style: DalmTypography.caption.copyWith(
                  color: DalmColors.textWarm,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 28),
              ProfileNotificationToggleCard(
                title: '오늘 한 장 기록 알림',
                description: '오늘의 기록을 잊지 않도록 알려드려요.',
                value: settings.validationEnabled,
                onChanged: _saving.contains(NotificationSetting.dailyRecord)
                    ? null
                    : (value) =>
                          _setSetting(NotificationSetting.dailyRecord, value),
              ),
              const SizedBox(height: 10),
              ProfileNotificationToggleCard(
                title: '평행한 순간 발견',
                description: '새로운 매칭이 발견되면 알려드려요.',
                value: settings.matchEnabled,
                onChanged: _saving.contains(NotificationSetting.match)
                    ? null
                    : (value) => _setSetting(NotificationSetting.match, value),
              ),
              const SizedBox(height: 10),
              ProfileNotificationToggleCard(
                title: '새 엽서 도착',
                description: '익명 엽서가 도착하면 알려드려요.',
                value: settings.postcardEnabled,
                onChanged: _saving.contains(NotificationSetting.postcard)
                    ? null
                    : (value) =>
                          _setSetting(NotificationSetting.postcard, value),
              ),
              const SizedBox(height: 10),
              ProfileNotificationToggleCard(
                title: '7일 탐색 종료',
                description: '매칭 여부와 기록 보관을 알려드려요.',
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
