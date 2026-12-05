import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/token_storage_provider.dart';
import '../../data/providers/notification_data_providers.dart';
import '../view_models/fcm_registration_controller.dart';
import '../view_models/notification_list_view_model.dart';

final fcmRegistrationControllerProvider = Provider<FcmRegistrationController>((
  ref,
) {
  final controller = FcmRegistrationController(
    permissionService: ref.watch(notificationPermissionServiceProvider),
    messagingService: ref.watch(fcmMessagingServiceProvider),
    deviceTokenRepository: ref.watch(deviceTokenRepositoryProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    onForegroundMessage: () {
      ref.invalidate(notificationListViewModelProvider);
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
