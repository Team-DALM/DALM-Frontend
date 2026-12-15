import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';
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
           tokenStorage ?? const SecureTokenStorage(FlutterSecureStorage());

  final String imageUrl;

  /// 받을 크기. 크기가 다르면 주소가 달라 캐시도 따로 잡힌다.
  final DalmImageSize size;
  final TokenStorage _tokenStorage;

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
    return key.loadImage(key, decode);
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
