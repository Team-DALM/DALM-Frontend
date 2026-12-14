import 'package:dio/dio.dart';

import '../../../l10n/l10n.dart';
import '../../storage/token_storage.dart';
import '../auth/token_refresher.dart';

final class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._tokenStorage,
    required this._tokenRefresher,
  });

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final TokenRefresher _tokenRefresher;

  static const requiresAuthKey = 'requiresAuth';
  static const retryAttemptedKey = 'authRetryAttempted';

  static const _accessTokenExpiredCode = 'ACCESS_TOKEN_EXPIRED';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final requiresAuth = options.extra[requiresAuthKey] as bool? ?? true;

    if (!requiresAuth) {
      handler.next(options);
      return;
    }

    try {
      final accessToken = await _tokenStorage.readAccessToken();

      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }

      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: error,
          stackTrace: stackTrace,
          message: DalmL10n.current.coreAuthAccessTokenReadFailed,
        ),
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final requestOptions = err.requestOptions;

    if (!_shouldRefresh(err)) {
      handler.next(err);
      return;
    }

    var refreshed = false;
    try {
      final tokenPair = await _tokenRefresher.refreshTokens();
      refreshed = true;

      requestOptions.extra[retryAttemptedKey] = true;

      requestOptions.headers['Authorization'] =
          'Bearer ${tokenPair.accessToken}';

      final requestData = requestOptions.data;

      if (requestData is FormData) {
        requestOptions.data = requestData.clone();
      }

      final response = await _dio.fetch<dynamic>(requestOptions);

      handler.resolve(response);
    } catch (refreshError, stackTrace) {
      if (_shouldClearTokens(refreshError) &&
          (!refreshed ||
              refreshError is DioException &&
                  refreshError.response?.statusCode == 401)) {
        await _tokenStorage.clearTokens();
      }

      if (refreshError is DioException) {
        handler.reject(refreshError);
        return;
      }

      handler.reject(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.unknown,
          error: refreshError,
          stackTrace: stackTrace,
          message: DalmL10n.current.coreAuthTokenRefreshFailed,
        ),
      );
    }
  }

  bool _shouldRefresh(DioException exception) {
    final requestOptions = exception.requestOptions;

    final requiresAuth = requestOptions.extra[requiresAuthKey] as bool? ?? true;

    final retryAttempted =
        requestOptions.extra[retryAttemptedKey] as bool? ?? false;

    final isUnauthorized = exception.response?.statusCode == 401;
    final errorCode = _readErrorCode(exception.response?.data);

    final isRefreshableError =
        errorCode == null || errorCode == _accessTokenExpiredCode;

    return requiresAuth &&
        !retryAttempted &&
        isUnauthorized &&
        isRefreshableError;
  }

  String? _readErrorCode(dynamic data) {
    if (data is! Map) {
      return null;
    }

    final error = data['error'];

    if (error is! Map) {
      return null;
    }

    final code = error['code'];

    return code is String ? code : null;
  }

  bool _shouldClearTokens(Object error) {
    if (error is StateError) {
      return true;
    }

    if (error is DioException) {
      final statusCode = error.response?.statusCode;

      return statusCode == 401 || statusCode == 403;
    }

    return false;
  }
}
