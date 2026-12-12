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

  @override
  Future<NetworkImage> obtainKey(ImageConfiguration configuration) {
    final resolvedUrl = resolveImageUrl(imageUrl);
    final canUseToken =
        dotenv.isInitialized &&
        Uri.parse(resolvedUrl).origin == Uri.parse(AppConfig.apiBaseUrl).origin;
    if (!canUseToken) return SynchronousFuture(NetworkImage(resolvedUrl));
    return _authenticatedKey(resolvedUrl);
  }

  Future<NetworkImage> _authenticatedKey(String resolvedUrl) async {
    final accessToken = await _tokenStorage.readAccessToken();

    return NetworkImage(
      resolvedUrl,
      headers: accessToken == null || accessToken.isEmpty
          ? null
          : {'Authorization': 'Bearer $accessToken'},
    );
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
