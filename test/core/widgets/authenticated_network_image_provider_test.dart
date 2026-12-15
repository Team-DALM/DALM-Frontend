import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_entrance.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    dotenv.loadFromString(
      envString: 'API_BASE_URL=https://api.example.com/v1/',
    );
  });

  test('같은 사진을 다시 빌드하면 이미지 스트림을 유지한다', () {
    final first = AuthenticatedNetworkImageProvider(
      '/photos/1',
      size: DalmImageSize.thumb,
    );
    final rebuilt = AuthenticatedNetworkImageProvider(
      '/photos/1',
      size: DalmImageSize.thumb,
    );
    expect(rebuilt, first);
    expect(rebuilt.hashCode, first.hashCode);
    expect(
      AuthenticatedNetworkImageProvider('/photos/2', size: DalmImageSize.thumb),
      isNot(first),
    );
    expect(
      AuthenticatedNetworkImageProvider(
        '/photos/1',
        size: DalmImageSize.thumb,
        tokenStorage: const _MemoryTokenStorage('other'),
      ),
      isNot(first),
    );
    expect(
      AuthenticatedNetworkImageProvider(
        '/photos/1',
        size: DalmImageSize.medium,
      ),
      isNot(first),
    );
  });

  test('서버 사진 주소에만 크기를 붙이고, 원본은 쿼리 없이 둔다', () {
    String resolve(String url, DalmImageSize size) =>
        AuthenticatedNetworkImageProvider.resolveImageUrl(url, size: size);

    expect(
      resolve('/v1/photos/p1/image', DalmImageSize.thumb),
      'https://api.example.com/v1/photos/p1/image?size=thumb',
    );
    expect(
      resolve(
        'https://api.example.com/v1/photos/p1/image',
        DalmImageSize.medium,
      ),
      'https://api.example.com/v1/photos/p1/image?size=medium',
    );
    expect(
      resolve('/v1/photos/p1/image', DalmImageSize.full),
      'https://api.example.com/v1/photos/p1/image',
    );
    // 이미 크기가 있거나, 사진 주소가 아니거나, 다른 서버면 그대로 둔다.
    expect(
      resolve('/v1/photos/p1/image?size=medium', DalmImageSize.thumb),
      'https://api.example.com/v1/photos/p1/image?size=medium',
    );
    expect(
      resolve('/v1/users/me/avatar', DalmImageSize.thumb),
      'https://api.example.com/v1/users/me/avatar',
    );
    expect(
      resolve('https://picsum.photos/id/1/400/400', DalmImageSize.thumb),
      'https://picsum.photos/id/1/400/400',
    );
  });

  test('상대 이미지 경로를 API 서버의 절대 URL로 변환하고 토큰을 추가한다', () async {
    final provider = AuthenticatedNetworkImageProvider(
      '/v1/photos/photo-1/image',
      size: DalmImageSize.full,
      tokenStorage: _MemoryTokenStorage('access-token'),
    );

    final key = await provider.obtainKey(ImageConfiguration.empty);

    expect(key.url, 'https://api.example.com/v1/photos/photo-1/image');
    expect(key.headers, {'Authorization': 'Bearer access-token'});
  });

  test('같은 API 서버의 절대 이미지 URL에는 토큰을 추가한다', () async {
    final provider = AuthenticatedNetworkImageProvider(
      'https://api.example.com/v1/photos/photo-1/image',
      size: DalmImageSize.full,
      tokenStorage: _MemoryTokenStorage('access-token'),
    );
    final key = await provider.obtainKey(ImageConfiguration.empty);
    expect(key.headers, {'Authorization': 'Bearer access-token'});
  });

  testWidgets('받아 둔 사진은 진입 효과가 끝나 다시 붙어도 깜빡이지 않는다', (tester) async {
    final storage = _CountingTokenStorage('access-token');
    final provider = AuthenticatedNetworkImageProvider(
      '/v1/photos/flicker/image',
      size: DalmImageSize.full,
      tokenStorage: storage,
    );
    // 처음 한 번은 토큰을 읽어 키를 만들고, 그 키로 사진을 받아 둔 상태를 만든다.
    final key = (await tester.runAsync(
      () => provider.obtainKey(ImageConfiguration.empty),
    ))!;
    final image = (await tester.runAsync(() => createTestImage()))!;
    PaintingBinding.instance.imageCache.putIfAbsent(
      key,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image)),
      ),
    );
    final readsBefore = storage.reads;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DalmEntrance(
          child: SizedBox(
            width: 100,
            height: 100,
            child: Image(image: provider),
          ),
        ),
      ),
    );
    RawImage raw() => tester.widget<RawImage>(find.byType(RawImage));
    expect(raw().image, isNotNull);

    // 진입 효과가 끝나는 순간 감싼 겹이 빠지며 사진 위젯이 다시 붙는다.
    for (var elapsed = 0; elapsed <= 480; elapsed += 16) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(raw().image, isNotNull, reason: '$elapsed ms');
    }
    expect(storage.reads, readsBefore);
  });

  test('이미 완전한 이미지 URL이면 주소를 변경하지 않는다', () async {
    final provider = AuthenticatedNetworkImageProvider(
      'https://cdn.example.com/photo.jpg',
      size: DalmImageSize.full,
      tokenStorage: _MemoryTokenStorage('access-token'),
    );

    final key = await provider.obtainKey(ImageConfiguration.empty);

    expect(key.url, 'https://cdn.example.com/photo.jpg');
    expect(key.headers, isNull);
  });
}

final class _MemoryTokenStorage implements TokenStorage {
  const _MemoryTokenStorage(this.accessToken);

  final String? accessToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clearTokens() async {}
}

final class _CountingTokenStorage implements TokenStorage {
  _CountingTokenStorage(this.accessToken);

  final String accessToken;
  var reads = 0;

  @override
  Future<String?> readAccessToken() async {
    reads++;
    return accessToken;
  }

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clearTokens() async {}
}
