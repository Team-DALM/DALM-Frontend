import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';
import '../repositories/notification_repository_impl.dart';
import '../services/notification_permission_service.dart';

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>((ref) {
      return FirebaseNotificationPermissionService(FirebaseMessaging.instance);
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
