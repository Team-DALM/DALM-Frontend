import '../entities/moment_management.dart';

abstract interface class MomentManagementRepository {
  Future<SearchNotificationSettings> getSearchNotifications();
  Future<SearchNotificationSettings> setSearchNotifications(bool enabled);
  Future<SearchNotificationSettings> setNotificationSetting(
    NotificationSetting setting,
    bool enabled,
  );
  Future<void> deletePhoto(String photoId);
  Future<bool> canRegisterToday();
}
