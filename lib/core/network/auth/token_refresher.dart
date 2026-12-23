import 'package:dio/dio.dart';

import '../../../l10n/l10n.dart';
import '../../storage/token_storage.dart';
import '../dto/api_response_dto.dart';
import '../dto/token_pair_dto.dart';

final class TokenRefresher {
  TokenRefresher({required this._dio, required this._tokenStorage});

  /// 지금 앱이 쓰는 것. 사진 요청은 Dio를 거치지 않지만, 재발급은 API 요청과
  /// 한 번만 하도록 같은 것을 함께 쓴다(`tokenRefresherProvider`가 정해 둔다).
  static TokenRefresher? current;

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<TokenPairDto>? _refreshingFuture;

  Future<TokenPairDto> refreshTokens() {
    final refreshingFuture = _refreshingFuture;

    if (refreshingFuture != null) {
      return refreshingFuture;
    }

    final future = _performRefresh().whenComplete(() {
      _refreshingFuture = null;
    });

    _refreshingFuture = future;

    return future;
  }

  Future<TokenPairDto> _performRefresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      throw StateError(DalmL10n.current.coreAuthRefreshTokenMissing);
    }

    final response = await _dio.post<Map<String, dynamic>>(
      'auth/refresh',
      data: {'refresh_token': refreshToken},
    );

    final responseBody = response.data;

    if (responseBody == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message: DalmL10n.current.coreAuthTokenRefreshEmptyResponse,
      );
    }

    final apiResponse = ApiResponseDto<TokenPairDto>.fromJson(responseBody, (
      json,
    ) {
      if (json is! Map) {
        throw FormatException(DalmL10n.current.coreAuthTokenRefreshInvalidData);
      }

      return TokenPairDto.fromJson(Map<String, dynamic>.from(json));
    });

    final tokenPair = apiResponse.data;

    if (tokenPair == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message:
            apiResponse.error?.message ??
            DalmL10n.current.coreAuthTokenRefreshFailed,
      );
    }

    if (await _tokenStorage.readRefreshToken() != refreshToken) {
      throw const SessionChangedDuringRefresh();
    }

    await _tokenStorage.saveTokens(
      accessToken: tokenPair.accessToken,
      refreshToken: tokenPair.refreshToken,
    );

    return tokenPair;
  }
}

final class SessionChangedDuringRefresh implements Exception {
  const SessionChangedDuringRefresh();
}
