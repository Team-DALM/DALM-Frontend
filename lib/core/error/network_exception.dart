import 'package:dio/dio.dart';

import '../../l10n/l10n.dart';
import '../network/dto/api_error_dto.dart';

enum NetworkExceptionType {
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  transformTimeout,
  connection,
  badCertificate,
  cancelled,
  badResponse,
  unknown,
}

final class NetworkException implements Exception {
  const NetworkException({
    required this.type,
    required this.message,
    this.statusCode,
    this.code,
    this.requestId,
  });

  final NetworkExceptionType type;
  final String message;
  final int? statusCode;
  final String? code;
  final String? requestId;

  factory NetworkException.fromDioException(DioException exception) {
    final l10n = DalmL10n.current;
    return switch (exception.type) {
      DioExceptionType.connectionTimeout => NetworkException(
        type: NetworkExceptionType.connectionTimeout,
        message: l10n.coreNetworkConnectionTimeout,
      ),
      DioExceptionType.sendTimeout => NetworkException(
        type: NetworkExceptionType.sendTimeout,
        message: l10n.coreNetworkSendTimeout,
      ),
      DioExceptionType.transformTimeout => NetworkException(
        type: NetworkExceptionType.transformTimeout,
        message: l10n.coreNetworkTransformTimeout,
      ),
      DioExceptionType.receiveTimeout => NetworkException(
        type: NetworkExceptionType.receiveTimeout,
        message: l10n.coreNetworkReceiveTimeout,
      ),
      DioExceptionType.connectionError => NetworkException(
        type: NetworkExceptionType.connection,
        message: l10n.coreNetworkConnectionError,
      ),
      DioExceptionType.badCertificate => NetworkException(
        type: NetworkExceptionType.badCertificate,
        message: l10n.coreNetworkBadCertificate,
      ),
      DioExceptionType.cancel => NetworkException(
        type: NetworkExceptionType.cancelled,
        message: l10n.coreNetworkCancelled,
      ),
      DioExceptionType.badResponse => _fromBadResponse(exception),
      DioExceptionType.unknown => NetworkException(
        type: NetworkExceptionType.unknown,
        message: l10n.coreNetworkUnknownError,
      ),
    };
  }

  static NetworkException _fromBadResponse(DioException exception) {
    final response = exception.response;
    final errorDto = _parseApiError(response?.data);

    return NetworkException(
      type: NetworkExceptionType.badResponse,
      message: errorDto?.message ?? DalmL10n.current.coreNetworkRequestFailed,
      statusCode: response?.statusCode,
      code: errorDto?.code,
      requestId: errorDto?.requestId,
    );
  }

  static ApiErrorDto? _parseApiError(dynamic data) {
    if (data is! Map) {
      return null;
    }

    final error = data['error'];

    if (error is! Map) {
      return null;
    }

    return ApiErrorDto.fromJson(Map<String, dynamic>.from(error));
  }

  @override
  String toString() => message;
}
