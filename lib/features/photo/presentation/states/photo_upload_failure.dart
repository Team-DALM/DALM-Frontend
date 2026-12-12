import 'dart:io';

import 'package:dalm/core/error/network_exception.dart';

enum PhotoUploadRecovery {
  retry('다시 시도하기'),
  choosePhoto('다른 사진 선택하기'),
  home('오늘 화면으로 돌아가기'),
  login('다시 로그인하기');

  const PhotoUploadRecovery(this.label);

  final String label;
}

final class PhotoUploadFailure {
  const PhotoUploadFailure._(
    this.message,
    this.recovery, {
    this.showFileSize = false,
  });

  static const unknown = PhotoUploadFailure._(
    '등록 결과를 확인하지 못했어요. 잠시 후 다시 시도해 주세요.',
    PhotoUploadRecovery.retry,
  );

  static const _tooLarge = PhotoUploadFailure._(
    '사진 용량이 너무 커요. 용량이 더 작은 사진을 선택해 주세요.',
    PhotoUploadRecovery.choosePhoto,
    showFileSize: true,
  );

  static const _unsupportedFormat = PhotoUploadFailure._(
    '지원하지 않는 사진 형식이에요. JPEG, PNG 또는 WEBP 사진을 선택해 주세요.',
    PhotoUploadRecovery.choosePhoto,
  );

  final String message;
  final PhotoUploadRecovery recovery;
  final bool showFileSize;

  factory PhotoUploadFailure.fromError(Object error) {
    if (error is FileSystemException) {
      return const PhotoUploadFailure._(
        '편집한 사진 파일을 읽을 수 없어요. 갤러리에서 사진을 다시 선택해 주세요.',
        PhotoUploadRecovery.choosePhoto,
      );
    }
    if (error is SocketException) return _connection;
    if (error is! NetworkException) return unknown;

    return switch (error.code) {
      'IMAGE_TOO_LARGE' => _tooLarge,
      'DUPLICATE_PHOTO' => const PhotoUploadFailure._(
        '이미 등록한 사진이에요. 다른 사진을 선택해 주세요.',
        PhotoUploadRecovery.choosePhoto,
      ),
      'TODAY_PHOTO_ALREADY_EXISTS' => const PhotoUploadFailure._(
        '오늘은 이미 사진을 등록했어요. 오늘 화면에서 확인해 주세요.',
        PhotoUploadRecovery.home,
      ),
      'ONBOARDING_REQUIRED' => const PhotoUploadFailure._(
        '가입 절차를 마친 뒤 사진을 등록할 수 있어요.',
        PhotoUploadRecovery.login,
      ),
      'UNSUPPORTED_IMAGE_FORMAT' => _unsupportedFormat,
      'IMAGE_CONTENT_TYPE_MISMATCH' => const PhotoUploadFailure._(
        '파일 내용과 사진 형식이 일치하지 않아요. 다른 사진을 선택해 주세요.',
        PhotoUploadRecovery.choosePhoto,
      ),
      'IMAGE_RESOLUTION_TOO_SMALL' => const PhotoUploadFailure._(
        '사진 해상도가 너무 낮아요. 더 선명한 원본 사진을 선택해 주세요.',
        PhotoUploadRecovery.choosePhoto,
      ),
      'INVALID_IMAGE_RATIO' => const PhotoUploadFailure._(
        '사진을 4:5 비율로 다시 맞춘 뒤 등록해 주세요.',
        PhotoUploadRecovery.choosePhoto,
      ),
      'INVALID_IMAGE' => const PhotoUploadFailure._(
        '열 수 없는 사진이에요. 다른 사진을 선택해 주세요.',
        PhotoUploadRecovery.choosePhoto,
      ),
      _ => _fromStatus(error),
    };
  }

  static const _connection = PhotoUploadFailure._(
    '서버에 연결하지 못했어요. Wi-Fi나 모바일 데이터 연결을 확인해 주세요.',
    PhotoUploadRecovery.retry,
  );
  static const _responseTimeout = PhotoUploadFailure._(
    '서버 응답이 늦어 등록 결과를 확인하지 못했어요. 사진은 이미 등록됐을 수 있어요.',
    PhotoUploadRecovery.retry,
  );

  static PhotoUploadFailure _fromStatus(NetworkException error) {
    return switch (error.statusCode) {
      401 => const PhotoUploadFailure._(
        '로그인이 필요해요. 다시 로그인한 뒤 등록해 주세요.',
        PhotoUploadRecovery.login,
      ),
      403 => const PhotoUploadFailure._(
        '현재 계정으로 사진을 등록할 수 없어요.',
        PhotoUploadRecovery.home,
      ),
      409 => const PhotoUploadFailure._(
        '지금은 이 사진을 등록할 수 없어요. 오늘 화면에서 등록 상태를 확인해 주세요.',
        PhotoUploadRecovery.home,
      ),
      413 => _tooLarge,
      415 => _unsupportedFormat,
      400 || 422 => const PhotoUploadFailure._(
        '서버가 등록 요청을 받아들이지 않았어요. 사진을 다시 선택해 주세요.',
        PhotoUploadRecovery.choosePhoto,
      ),
      408 || 504 => _responseTimeout,
      429 => const PhotoUploadFailure._(
        '요청이 많아요. 잠시 기다린 뒤 다시 시도해 주세요.',
        PhotoUploadRecovery.retry,
      ),
      int status when status >= 500 => const PhotoUploadFailure._(
        '서버에서 사진을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.',
        PhotoUploadRecovery.retry,
      ),
      _ => switch (error.type) {
        NetworkExceptionType.connection => _connection,
        NetworkExceptionType.connectionTimeout => const PhotoUploadFailure._(
          '서버 연결 시간이 초과됐어요. 인터넷 연결을 확인하고 잠시 후 다시 시도해 주세요.',
          PhotoUploadRecovery.retry,
        ),
        NetworkExceptionType.sendTimeout => const PhotoUploadFailure._(
          '사진 전송 시간이 초과됐어요. 연결이 안정적인 곳에서 다시 시도해 주세요.',
          PhotoUploadRecovery.retry,
          showFileSize: true,
        ),
        NetworkExceptionType.receiveTimeout => _responseTimeout,
        NetworkExceptionType.transformTimeout => const PhotoUploadFailure._(
          '서버 응답을 처리하는 시간이 길어져 등록 여부를 확인하지 못했어요.',
          PhotoUploadRecovery.retry,
        ),
        NetworkExceptionType.badCertificate => const PhotoUploadFailure._(
          '서버와 안전하게 연결할 수 없어요. 잠시 후 다시 시도해 주세요.',
          PhotoUploadRecovery.retry,
        ),
        NetworkExceptionType.cancelled => const PhotoUploadFailure._(
          '사진 전송이 중단됐어요.',
          PhotoUploadRecovery.retry,
        ),
        _ => unknown,
      },
    };
  }
}
