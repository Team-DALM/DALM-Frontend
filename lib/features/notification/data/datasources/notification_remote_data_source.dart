import 'package:dio/dio.dart';

import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';
import '../dtos/notification_dto.dart';
import '../dtos/notification_list_dto.dart';

abstract interface class NotificationRemoteDataSource {
  Future<NotificationListDto> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  });

  Future<NotificationDto> markAsRead(String notificationId);

  Future<void> markAllAsRead();

  Future<void> deleteNotification(String notificationId);
}

final class DioNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  const DioNotificationRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<NotificationListDto> getNotifications({
    bool unreadOnly = false,
    int size = 20,
    String? cursor,
  }) {
    return _requestData(
      request: () => _dio.get<Map<String, dynamic>>(
        'notifications',
        queryParameters: {
          'size': size,
          if (unreadOnly) 'unread_only': true,
          'cursor': ?cursor,
        },
      ),
      fromJson: NotificationListDto.fromJson,
      errorMessage: '알림 목록을 불러오지 못했습니다.',
    );
  }

  @override
  Future<NotificationDto> markAsRead(String notificationId) {
    return _requestData(
      request: () => _dio.patch<Map<String, dynamic>>(
        'notifications/$notificationId/read',
      ),
      fromJson: NotificationDto.fromJson,
      errorMessage: '알림을 읽음 처리하지 못했습니다.',
    );
  }

  @override
  Future<void> markAllAsRead() {
    return executeApiCall(() async {
      await _dio.patch<void>('notifications/read-all');
    });
  }

  @override
  Future<void> deleteNotification(String notificationId) {
    return executeApiCall(() async {
      await _dio.delete<void>(
        'notifications/${Uri.encodeComponent(notificationId)}',
      );
    });
  }

  Future<T> _requestData<T>({
    required Future<Response<Map<String, dynamic>>> Function() request,
    required T Function(Map<String, dynamic> json) fromJson,
    required String errorMessage,
  }) {
    return executeApiCall(() async {
      final response = await request();
      final responseBody = response.data;

      if (responseBody == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: '서버 응답이 비어 있습니다.',
        );
      }

      final apiResponse = ApiResponseDto<T>.fromJson(responseBody, (json) {
        if (json is! Map) {
          throw const FormatException('서버 응답의 data 형식이 올바르지 않습니다.');
        }

        return fromJson(Map<String, dynamic>.from(json));
      });
      final data = apiResponse.data;

      if (data == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: apiResponse.error?.message ?? errorMessage,
        );
      }

      return data;
    });
  }
}
