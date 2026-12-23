import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';
import '../network/auth/token_refresher.dart';
import '../storage/secure_token_storage.dart';
import '../storage/token_storage.dart';

/// 서버 사진(`/v1/photos/{id}/image`)을 받을 크기.
///
/// 서버가 축소본을 WebP로 따로 만들어 두므로, 화면에 보이는 크기에 맞춰
/// 고르면 받는 양이 크게 준다. 축소본이 아직 없는 사진은 서버가 원본을 준다.
enum DalmImageSize {
  /// 긴 변 약 400px. 목록·카드·달력·알림처럼 작게 보이는 곳.
  thumb('thumb'),

  /// 긴 변 약 1080px. 상세·매칭·엽서처럼 화면을 크게 채우는 곳.
  medium('medium'),

  /// 원본. 확대 보기처럼 꼭 필요한 곳만.
  full(null);

  const DalmImageSize(this.queryValue);

  /// `size` 쿼리 값. 원본은 쿼리를 붙이지 않는다(서버 기본값이 원본).
  final String? queryValue;
}

/// API의 상대 이미지 경로를 해석하고 현재 액세스 토큰으로 요청하는 이미지 제공자입니다.
final class AuthenticatedNetworkImageProvider
    extends ImageProvider<NetworkImage> {
  AuthenticatedNetworkImageProvider(
    this.imageUrl, {
    required this.size,
    TokenStorage? tokenStorage,
  }) : _tokenStorage =
           tokenStorage ?? const SecureTokenStorage(FlutterSecureStorage()),
       _canRenewToken = true;

  AuthenticatedNetworkImageProvider._again(
    AuthenticatedNetworkImageProvider source, {
    required this._canRenewToken,
  }) : imageUrl = source.imageUrl,
       size = source.size,
       _tokenStorage = source._tokenStorage;

  final String imageUrl;

  /// 받을 크기. 크기가 다르면 주소가 달라 캐시도 따로 잡힌다.
  final DalmImageSize size;
  final TokenStorage _tokenStorage;

  /// 401을 받으면 토큰을 재발급할지. 방금 재발급하고 다시 받는 요청이면 false라,
  /// 서버가 계속 거절해도 재발급을 되풀이하지 않는다.
  final bool _canRenewToken;

  /// 사진 주소마다 마지막으로 쓴 캐시 키. 키에 토큰 머리글이 들어가므로
  /// 주소만으로는 캐시를 찾을 수 없어 따로 기억한다.
  static final _recentKeys = <String, NetworkImage>{};
  static const _recentKeyLimit = 500;

  @override
  Future<NetworkImage> obtainKey(ImageConfiguration configuration) {
    final resolvedUrl = resolveImageUrl(imageUrl, size: size);
    final canUseToken =
        dotenv.isInitialized &&
        Uri.parse(resolvedUrl).origin == Uri.parse(AppConfig.apiBaseUrl).origin;
    if (!canUseToken) return SynchronousFuture(NetworkImage(resolvedUrl));

    // 이미 받았거나 받는 중이거나 화면에 떠 있는 사진이면 토큰을 다시 읽지 않고
    // 같은 키를 바로 돌려준다. 키를 비동기로 만들면 위젯이 다시 붙을 때마다
    // (예: 진입 효과가 끝나 감싼 겹이 바뀔 때) 사진이 한 프레임 비어 깜빡인다.
    final recent = _recentKeys[resolvedUrl];
    if (recent != null &&
        PaintingBinding.instance.imageCache.statusForKey(recent).tracked) {
      return SynchronousFuture(recent);
    }
    return _authenticatedKey(resolvedUrl);
  }

  Future<NetworkImage> _authenticatedKey(String resolvedUrl) async {
    final accessToken = await _tokenStorage.readAccessToken();

    final key = NetworkImage(
      resolvedUrl,
      headers: accessToken == null || accessToken.isEmpty
          ? null
          : {'Authorization': 'Bearer $accessToken'},
    );
    _recentKeys
      ..remove(resolvedUrl)
      ..[resolvedUrl] = key;
    if (_recentKeys.length > _recentKeyLimit) {
      _recentKeys.remove(_recentKeys.keys.first);
    }
    return key;
  }

  @override
  ImageStreamCompleter loadImage(
    NetworkImage key,
    ImageDecoderCallback decode,
  ) {
    // 받는 일은 그대로 NetworkImage가 한다. API는 사진 요청에 저장소 주소로 307을
    // 주는데, dart:io의 HttpClient는 다른 서버로 넘어갈 때 Authorization을 뗀다.
    return _PhotoStreamCompleter(this, key, key.loadImage(key, decode));
  }

  /// 받지 못한 채 화면에 떠 있는 사진을 모두 다시 받는다.
  ///
  /// 주소가 같으면 플러터의 Image는 데이터를 새로 받아 다시 그려도 사진을 다시
  /// 요청하지 않는다. 그래서 당겨서 새로고침할 때, 화면이 바뀌거나 앱으로 돌아올 때,
  /// 깨진 사진을 눌렀을 때 직접 부른다.
  static void retryFailed() {
    for (final photo in _PhotoStreamCompleter._failed.toList()) {
      photo._retry();
    }
  }

  /// [rejected]의 토큰이 거절됐을 때 쓸 새 토큰을 마련한다. 다시 받아 볼 만하면 true.
  Future<bool> _renewToken(NetworkImage rejected) async {
    final sent = rejected.headers?['Authorization'];
    if (sent == null) return false;
    try {
      final current = await _tokenStorage.readAccessToken();
      if (current == null || current.isEmpty) return false;
      // 그 사이 API 요청이나 다른 사진이 이미 재발급했으면 그 토큰을 쓴다.
      if (sent != 'Bearer $current') return true;
      final refresher = TokenRefresher.current;
      if (refresher == null) return false;
      await refresher.refreshTokens();
      return true;
    } on Object {
      // 로그아웃 처리는 API 요청 쪽에 맡기고, 사진은 받지 못한 것으로 둔다.
      return false;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is AuthenticatedNetworkImageProvider &&
      imageUrl == other.imageUrl &&
      size == other.size &&
      identical(_tokenStorage, other._tokenStorage);

  @override
  int get hashCode =>
      Object.hash(imageUrl, size, identityHashCode(_tokenStorage));

  static final _photoImagePath = RegExp(r'/photos/[^/]+/image$');

  /// 상대 경로를 API 주소로 바꾸고, 서버 사진이면 `size` 쿼리를 붙인다.
  ///
  /// 서버 응답의 사진 주소(`image_url` 등)는 크기 없이 오므로 여기서만 붙인다.
  /// API 밖의 주소(개발용 가짜 사진 등)나 이미 `size`가 있는 주소는 그대로 둔다.
  static String resolveImageUrl(String imageUrl, {DalmImageSize? size}) {
    final uri = Uri.parse(imageUrl);
    // 설정을 아직 읽지 않았으면(일부 테스트) 절대 주소는 그대로 쓴다.
    if (uri.hasScheme && !dotenv.isInitialized) return imageUrl;
    final apiBase = Uri.parse(AppConfig.apiBaseUrl);
    final resolved = uri.hasScheme ? uri : apiBase.resolveUri(uri);
    final queryValue = size?.queryValue;
    if (queryValue == null ||
        resolved.origin != apiBase.origin ||
        !_photoImagePath.hasMatch(resolved.path) ||
        resolved.queryParameters.containsKey('size')) {
      return uri.hasScheme ? imageUrl : resolved.toString();
    }
    return resolved
        .replace(
          queryParameters: {...resolved.queryParameters, 'size': queryValue},
        )
        .toString();
  }
}

/// 받지 못한 사진을 같은 위젯에서 다시 받을 수 있게 하는 스트림.
///
/// 실패한 스트림은 이미지 캐시에서 빠지지만 화면의 Image는 계속 듣고 있다. 다시 받을
/// 때는 캐시를 거쳐 새로 요청하고, 그 결과를 듣고 있던 Image에 그대로 이어 준다.
final class _PhotoStreamCompleter extends ImageStreamCompleter {
  _PhotoStreamCompleter(this._provider, this._key, ImageStreamCompleter first) {
    debugLabel = _key.url;
    _follow(
      ImageStream()..setCompleter(first),
      canRenewToken: _provider._canRenewToken,
    );
  }

  /// 받지 못했지만 아직 화면에 떠 있는 사진.
  static final _failed = <_PhotoStreamCompleter>{};

  final AuthenticatedNetworkImageProvider _provider;
  final NetworkImage _key;
  VoidCallback? _stopFollowing;
  var _isDisposed = false;

  void _follow(ImageStream source, {required bool canRenewToken}) {
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (image, _) => setImage(image),
      onChunk: reportImageChunkEvent,
      onError: (error, stackTrace) {
        source.removeListener(listener);
        _stopFollowing = null;
        unawaited(_onFailed(error, stackTrace, canRenewToken: canRenewToken));
      },
    );
    _stopFollowing = () => source.removeListener(listener);
    source.addListener(listener);
  }

  Future<void> _onFailed(
    Object error,
    StackTrace? stackTrace, {
    required bool canRenewToken,
  }) async {
    if (canRenewToken &&
        error is NetworkImageLoadException &&
        error.statusCode == 401 &&
        await _provider._renewToken(_key)) {
      if (!_isDisposed) _requestAgain(canRenewToken: false);
      return;
    }
    if (_isDisposed) return;
    _failed.add(this);
    reportError(
      context: ErrorDescription('while loading a photo'),
      exception: error,
      stack: stackTrace,
      silent: true,
    );
  }

  void _retry() {
    _failed.remove(this);
    _requestAgain(canRenewToken: true);
  }

  void _requestAgain({required bool canRenewToken}) {
    final provider = AuthenticatedNetworkImageProvider._again(
      _provider,
      canRenewToken: canRenewToken,
    );
    // 토큰 재발급은 새로 요청하는 스트림이 스스로 한다.
    _follow(provider.resolve(ImageConfiguration.empty), canRenewToken: false);
  }

  @override
  void onDisposed() {
    _isDisposed = true;
    _failed.remove(this);
    _stopFollowing?.call();
    _stopFollowing = null;
    super.onDisposed();
  }
}
