import 'dart:io';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/l10n/l10n.dart';

enum PhotoUploadRecovery {
  retry,
  choosePhoto,
  home,
  login;

  /// 화면 밖에서 쓰는 현재 언어의 버튼 글.
  String get label => labelFor(DalmL10n.current);

  /// [l10n] 언어로 쓴 버튼 글. 위젯에서는 `context.l10n`을 넘긴다.
  String labelFor(AppLocalizations l10n) => switch (this) {
    retry => l10n.photoUploadRecoveryRetry,
    choosePhoto => l10n.commonChooseAnotherPhoto,
    home => l10n.photoBackToTodayScreen,
    login => l10n.photoUploadRecoveryLogin,
  };
}

/// 실패 안내 문구의 종류. 문구는 보여 줄 때 화면 언어로 고른다.
enum _PhotoUploadFailureReason {
  unknown,
  tooLarge,
  unsupportedFormat,
  fileUnreadable,
  duplicate,
  todayAlreadyExists,
  onboardingRequired,
  contentTypeMismatch,
  resolutionTooSmall,
  invalidRatio,
  invalidImage,
  connection,
  responseTimeout,
  unauthorized,
  forbidden,
  conflict,
  badRequest,
  tooManyRequests,
  serverError,
  connectionTimeout,
  sendTimeout,
  transformTimeout,
  badCertificate,
  cancelled,
}

final class PhotoUploadFailure {
  const PhotoUploadFailure._(
    this._reason,
    this.recovery, {
    this.showFileSize = false,
  });

  static const unknown = PhotoUploadFailure._(
    _PhotoUploadFailureReason.unknown,
    PhotoUploadRecovery.retry,
  );

  static const _tooLarge = PhotoUploadFailure._(
    _PhotoUploadFailureReason.tooLarge,
    PhotoUploadRecovery.choosePhoto,
    showFileSize: true,
  );

  static const _unsupportedFormat = PhotoUploadFailure._(
    _PhotoUploadFailureReason.unsupportedFormat,
    PhotoUploadRecovery.choosePhoto,
  );

  final _PhotoUploadFailureReason _reason;
  final PhotoUploadRecovery recovery;
  final bool showFileSize;

  /// 화면 밖에서 쓰는 현재 언어의 안내 문구.
  String get message => messageFor(DalmL10n.current);

  /// [l10n] 언어로 쓴 안내 문구. 위젯에서는 `context.l10n`을 넘긴다.
  String messageFor(AppLocalizations l10n) => switch (_reason) {
    _PhotoUploadFailureReason.unknown => l10n.photoUploadFailureUnknown,
    _PhotoUploadFailureReason.tooLarge => l10n.photoUploadFailureTooLarge,
    _PhotoUploadFailureReason.unsupportedFormat =>
      l10n.photoUploadFailureUnsupportedFormat,
    _PhotoUploadFailureReason.fileUnreadable =>
      l10n.photoUploadFailureFileUnreadable,
    _PhotoUploadFailureReason.duplicate => l10n.photoUploadFailureDuplicate,
    _PhotoUploadFailureReason.todayAlreadyExists =>
      l10n.photoUploadFailureTodayAlreadyExists,
    _PhotoUploadFailureReason.onboardingRequired =>
      l10n.photoUploadFailureOnboardingRequired,
    _PhotoUploadFailureReason.contentTypeMismatch =>
      l10n.photoUploadFailureContentTypeMismatch,
    _PhotoUploadFailureReason.resolutionTooSmall =>
      l10n.photoUploadFailureResolutionTooSmall,
    _PhotoUploadFailureReason.invalidRatio =>
      l10n.photoUploadFailureInvalidRatio,
    _PhotoUploadFailureReason.invalidImage =>
      l10n.photoUploadFailureInvalidImage,
    _PhotoUploadFailureReason.connection => l10n.photoUploadFailureConnection,
    _PhotoUploadFailureReason.responseTimeout =>
      l10n.photoUploadFailureResponseTimeout,
    _PhotoUploadFailureReason.unauthorized =>
      l10n.photoUploadFailureUnauthorized,
    _PhotoUploadFailureReason.forbidden => l10n.photoUploadFailureForbidden,
    _PhotoUploadFailureReason.conflict => l10n.photoUploadFailureConflict,
    _PhotoUploadFailureReason.badRequest => l10n.photoUploadFailureBadRequest,
    _PhotoUploadFailureReason.tooManyRequests =>
      l10n.photoUploadFailureTooManyRequests,
    _PhotoUploadFailureReason.serverError => l10n.photoUploadFailureServerError,
    _PhotoUploadFailureReason.connectionTimeout =>
      l10n.photoUploadFailureConnectionTimeout,
    _PhotoUploadFailureReason.sendTimeout => l10n.photoUploadFailureSendTimeout,
    _PhotoUploadFailureReason.transformTimeout =>
      l10n.photoUploadFailureTransformTimeout,
    _PhotoUploadFailureReason.badCertificate =>
      l10n.photoUploadFailureBadCertificate,
    _PhotoUploadFailureReason.cancelled => l10n.photoUploadFailureCancelled,
  };

  factory PhotoUploadFailure.fromError(Object error) {
    if (error is FileSystemException) {
      return const PhotoUploadFailure._(
        _PhotoUploadFailureReason.fileUnreadable,
        PhotoUploadRecovery.choosePhoto,
      );
    }
    if (error is SocketException) return _connection;
    if (error is! NetworkException) return unknown;

    return switch (error.code) {
      'IMAGE_TOO_LARGE' => _tooLarge,
      'DUPLICATE_PHOTO' => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.duplicate,
        PhotoUploadRecovery.choosePhoto,
      ),
      'TODAY_PHOTO_ALREADY_EXISTS' => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.todayAlreadyExists,
        PhotoUploadRecovery.home,
      ),
      'ONBOARDING_REQUIRED' => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.onboardingRequired,
        PhotoUploadRecovery.login,
      ),
      'UNSUPPORTED_IMAGE_FORMAT' => _unsupportedFormat,
      'IMAGE_CONTENT_TYPE_MISMATCH' => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.contentTypeMismatch,
        PhotoUploadRecovery.choosePhoto,
      ),
      'IMAGE_RESOLUTION_TOO_SMALL' => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.resolutionTooSmall,
        PhotoUploadRecovery.choosePhoto,
      ),
      'INVALID_IMAGE_RATIO' => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.invalidRatio,
        PhotoUploadRecovery.choosePhoto,
      ),
      'INVALID_IMAGE' => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.invalidImage,
        PhotoUploadRecovery.choosePhoto,
      ),
      _ => _fromStatus(error),
    };
  }

  static const _connection = PhotoUploadFailure._(
    _PhotoUploadFailureReason.connection,
    PhotoUploadRecovery.retry,
  );
  static const _responseTimeout = PhotoUploadFailure._(
    _PhotoUploadFailureReason.responseTimeout,
    PhotoUploadRecovery.retry,
  );

  static PhotoUploadFailure _fromStatus(NetworkException error) {
    return switch (error.statusCode) {
      401 => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.unauthorized,
        PhotoUploadRecovery.login,
      ),
      403 => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.forbidden,
        PhotoUploadRecovery.home,
      ),
      409 => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.conflict,
        PhotoUploadRecovery.home,
      ),
      413 => _tooLarge,
      415 => _unsupportedFormat,
      400 || 422 => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.badRequest,
        PhotoUploadRecovery.choosePhoto,
      ),
      408 || 504 => _responseTimeout,
      429 => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.tooManyRequests,
        PhotoUploadRecovery.retry,
      ),
      int status when status >= 500 => const PhotoUploadFailure._(
        _PhotoUploadFailureReason.serverError,
        PhotoUploadRecovery.retry,
      ),
      _ => switch (error.type) {
        NetworkExceptionType.connection => _connection,
        NetworkExceptionType.connectionTimeout => const PhotoUploadFailure._(
          _PhotoUploadFailureReason.connectionTimeout,
          PhotoUploadRecovery.retry,
        ),
        NetworkExceptionType.sendTimeout => const PhotoUploadFailure._(
          _PhotoUploadFailureReason.sendTimeout,
          PhotoUploadRecovery.retry,
          showFileSize: true,
        ),
        NetworkExceptionType.receiveTimeout => _responseTimeout,
        NetworkExceptionType.transformTimeout => const PhotoUploadFailure._(
          _PhotoUploadFailureReason.transformTimeout,
          PhotoUploadRecovery.retry,
        ),
        NetworkExceptionType.badCertificate => const PhotoUploadFailure._(
          _PhotoUploadFailureReason.badCertificate,
          PhotoUploadRecovery.retry,
        ),
        NetworkExceptionType.cancelled => const PhotoUploadFailure._(
          _PhotoUploadFailureReason.cancelled,
          PhotoUploadRecovery.retry,
        ),
        _ => unknown,
      },
    };
  }
}
