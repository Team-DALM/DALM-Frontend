import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/moment_management.dart';
import '../../domain/repositories/moment_management_repository.dart';

final class MomentManagementRepositoryImpl
    implements MomentManagementRepository {
  MomentManagementRepositoryImpl(this._dio);
  final Dio _dio;

  @override
  Future<SearchNotificationSettings> getSearchNotifications() async {
    final data = await _requestData('notification-settings');
    return _settings(data);
  }

  @override
  Future<SearchNotificationSettings> setSearchNotifications(
    bool enabled,
  ) async {
    final data = await _requestData(
      'notification-settings',
      method: 'PATCH',
      body: {'match_enabled': enabled, 'search_expired_enabled': enabled},
    );
    return _settings(data);
  }

  @override
  Future<SearchNotificationSettings> setNotificationSetting(
    NotificationSetting setting,
    bool enabled,
  ) async {
    final field = switch (setting) {
      NotificationSetting.dailyRecord => 'validation_enabled',
      NotificationSetting.match => 'match_enabled',
      NotificationSetting.postcard => 'postcard_enabled',
      NotificationSetting.searchExpired => 'search_expired_enabled',
    };
    final data = await _requestData(
      'notification-settings',
      method: 'PATCH',
      body: {field: enabled},
    );
    return _settings(data);
  }

  @override
  Future<void> deletePhoto(String photoId) {
    return executeApiCall(() async {
      await _dio.delete<void>(
        'photos/${Uri.encodeComponent(photoId)}',
        options: Options(validateStatus: (status) => status == 204),
      );
    });
  }

  @override
  Future<bool> canRegisterToday() async {
    final data = await _requestData('photos/today');
    return data['can_register'] as bool;
  }

  SearchNotificationSettings _settings(Map<String, dynamic> data) {
    return SearchNotificationSettings(
      validationEnabled: data['validation_enabled'] as bool,
      matchEnabled: data['match_enabled'] as bool,
      postcardEnabled: data['postcard_enabled'] as bool,
      searchExpiredEnabled: data['search_expired_enabled'] as bool,
      systemEnabled: data['system_enabled'] as bool,
    );
  }

  Future<Map<String, dynamic>> _requestData(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
  }) {
    return executeApiCall(() async {
      final response = await _dio.request<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(method: method),
      );
      final json = response.data;
      if (json == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: DalmL10n.current.commonEmptyServerResponse,
        );
      }
      final envelope = ApiResponseDto<Map<String, dynamic>>.fromJson(json, (
        data,
      ) {
        if (data is! Map) {
          throw FormatException(DalmL10n.current.momentManagementInvalidData);
        }
        return Map<String, dynamic>.from(data);
      });
      if (!envelope.isSuccess || envelope.data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message:
              envelope.error?.message ??
              DalmL10n.current.momentManagementRequestFailed,
        );
      }
      return envelope.data!;
    });
  }
}
