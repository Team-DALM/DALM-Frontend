import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/repositories/device_token_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/device_token_remote_data_source.dart';
import '../datasources/notification_remote_data_source.dart';
import '../repositories/device_token_repository_impl.dart';
import '../repositories/notification_repository_impl.dart';
import '../services/fcm_messaging_service.dart';
import '../services/notification_permission_service.dart';

final fcmMessagingServiceProvider = Provider<FcmMessagingService>((ref) {
  return FirebaseFcmMessagingService(FirebaseMessaging.instance);
});

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>((ref) {
      return FirebaseNotificationPermissionService(FirebaseMessaging.instance);
    });

final deviceTokenRemoteDataSourceProvider =
    Provider<DeviceTokenRemoteDataSource>((ref) {
      final dio = ref.watch(dioProvider);

      return DioDeviceTokenRemoteDataSource(dio);
    });

final deviceTokenRepositoryProvider = Provider<DeviceTokenRepository>((ref) {
  final remoteDataSource = ref.watch(deviceTokenRemoteDataSourceProvider);

  return DeviceTokenRepositoryImpl(remoteDataSource);
});

final notificationRemoteDataSourceProvider =
    Provider<NotificationRemoteDataSource>((ref) {
      final dio = ref.watch(dioProvider);

      return DioNotificationRemoteDataSource(dio);
    });

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final remoteDataSource = ref.watch(notificationRemoteDataSourceProvider);

  return NotificationRepositoryImpl(remoteDataSource);
});
