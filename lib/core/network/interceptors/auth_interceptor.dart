import 'package:dio/dio.dart';

import '../../../l10n/l10n.dart';
import '../../storage/token_storage.dart';
import '../auth/session_end.dart';
import '../auth/token_refresher.dart';

final class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._tokenStorage,
    required this._tokenRefresher,
    this._onSessionEnded,
  });

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final TokenRefresher _tokenRefresher;

  /// 서버가 로그인을 더 받아 주지 않아 저장된 토큰을 지운 뒤에 부른다.
  final void Function(SessionEndReason reason)? _onSessionEnded;

  static const requiresAuthKey = 'requiresAuth';
  static const retryAttemptedKey = 'authRetryAttempted';

  static const _accessTokenExpiredCode = 'ACCESS_TOKEN_EXPIRED';
  static const _accountRestrictedCode = 'ACCOUNT_RESTRICTED';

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

    if (_isAccountRestricted(err)) {
      await _endRestrictedSession(requestOptions);
      handler.next(err);
      return;
    }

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
        await _endSession(
          _readRestricted(refreshError)
              ? SessionEndReason.restricted
              : SessionEndReason.expired,
        );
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

  /// 이용 제한은 토큰을 다시 받아도 풀리지 않으므로 바로 로그인을 끝낸다.
  bool _isAccountRestricted(DioException exception) {
    final requiresAuth =
        exception.requestOptions.extra[requiresAuthKey] as bool? ?? true;

    return requiresAuth && _readRestricted(exception);
  }

  bool _readRestricted(Object error) {
    return error is DioException &&
        error.response?.statusCode == 403 &&
        _readErrorCode(error.response?.data) == _accountRestrictedCode;
  }

  Future<void> _endRestrictedSession(RequestOptions options) async {
    try {
      // 그사이 다른 계정으로 로그인했으면 그 로그인은 건드리지 않는다.
      final accessToken = await _tokenStorage.readAccessToken();
      if (options.headers['Authorization'] != 'Bearer $accessToken') return;
    } on Object {
      return;
    }
    await _endSession(SessionEndReason.restricted);
  }

  Future<void> _endSession(SessionEndReason reason) async {
    try {
      await _tokenStorage.clearTokens();
    } on Object {
      // 지우지 못해도 다음에 앱을 켤 때 서버가 다시 거절해 로그인으로 간다.
    }
    _onSessionEnded?.call(reason);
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
