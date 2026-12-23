import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/storage/token_storage_provider.dart';
import '../../../photo/data/providers/photo_analysis_providers.dart';
import '../../data/providers/notification_data_providers.dart';
import '../routes/notification_navigation.dart';
import '../routes/notification_target_location.dart';
import 'unread_notification_count_provider.dart';
import '../view_models/fcm_registration_controller.dart';
import '../view_models/notification_list_view_model.dart';

final pendingNotificationLocationProvider =
    NotifierProvider<PendingNotificationLocation, String?>(
      PendingNotificationLocation.new,
    );

final class PendingNotificationLocation extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String location) => state = location;

  String? take() {
    final location = state;
    state = null;
    return location;
  }
}

final fcmRegistrationControllerProvider = Provider<FcmRegistrationController>((
  ref,
) {
  final controller = FcmRegistrationController(
    permissionService: ref.watch(notificationPermissionServiceProvider),
    messagingService: ref.watch(fcmMessagingServiceProvider),
    deviceTokenRepository: ref.watch(deviceTokenRepositoryProvider),
    notificationRepository: ref.watch(notificationRepositoryProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    onForegroundMessage: (data) {
      ref.invalidate(notificationListViewModelProvider);
      ref.invalidate(unreadNotificationCountProvider);
      // 사진 검증 결과 푸시면 분석 화면이 바로 다시 조회하게 한다.
      final photoId = data.targetId;
      if (data.targetType?.trim().toUpperCase() == 'PHOTO' && photoId != null) {
        ref.read(photoStatusSignalsProvider).notifyChanged(photoId);
      }
    },
    onNotificationOpened: (data, isInitial) {
      final location = notificationDataTargetLocation(
        type: data.type,
        targetType: data.targetType,
        targetId: data.targetId,
      );
      if (location == null) return;

      ref.invalidate(notificationListViewModelProvider);
      ref.invalidate(unreadNotificationCountProvider);
      if (isInitial) {
        ref.read(pendingNotificationLocationProvider.notifier).set(location);
      } else {
        openNotificationLocation(ref.read(appRouterProvider), location);
      }
    },
  );

  ref.onDispose(() => unawaited(controller.dispose()));
  return controller;
});

final startFcmRegistrationProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    try {
      await ref
          .read(fcmRegistrationControllerProvider)
          .startAfterAuthentication();
    } on Object {
      // Firebase 설정 문제도 로그인과 앱 진입을 막지 않도록 한다.
    }
  };
});

final endFcmSessionProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    ref.read(pendingNotificationLocationProvider.notifier).take();
    try {
      await ref.read(fcmRegistrationControllerProvider).endSession();
    } finally {
      ref.invalidate(fcmRegistrationControllerProvider);
    }
  };
});
