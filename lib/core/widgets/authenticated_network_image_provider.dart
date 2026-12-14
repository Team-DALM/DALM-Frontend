import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';
import '../storage/secure_token_storage.dart';
import '../storage/token_storage.dart';

/// API의 상대 이미지 경로를 해석하고 현재 액세스 토큰으로 요청하는 이미지 제공자입니다.
final class AuthenticatedNetworkImageProvider
    extends ImageProvider<NetworkImage> {
  AuthenticatedNetworkImageProvider(this.imageUrl, {TokenStorage? tokenStorage})
    : _tokenStorage =
          tokenStorage ?? const SecureTokenStorage(FlutterSecureStorage());

  final String imageUrl;
  final TokenStorage _tokenStorage;

  /// 사진 주소마다 마지막으로 쓴 캐시 키. 키에 토큰 머리글이 들어가므로
  /// 주소만으로는 캐시를 찾을 수 없어 따로 기억한다.
  static final _recentKeys = <String, NetworkImage>{};
  static const _recentKeyLimit = 500;

  @override
  Future<NetworkImage> obtainKey(ImageConfiguration configuration) {
    final resolvedUrl = resolveImageUrl(imageUrl);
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
      identical(_tokenStorage, other._tokenStorage);

  @override
  int get hashCode => Object.hash(imageUrl, identityHashCode(_tokenStorage));

  static String resolveImageUrl(String imageUrl) {
    final uri = Uri.parse(imageUrl);
    if (uri.hasScheme) return imageUrl;
    return Uri.parse(AppConfig.apiBaseUrl).resolveUri(uri).toString();
  }
}
