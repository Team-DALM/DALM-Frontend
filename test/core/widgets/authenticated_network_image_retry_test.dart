import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dalm/core/network/auth/token_refresher.dart';
import 'package:dalm/core/storage/token_storage.dart';
import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/core/widgets/dalm_refresh.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    dotenv.loadFromString(
      envString: 'API_BASE_URL=https://api.example.com/v1/',
    );
  });

  late _PhotoServer server;
  late _TokenStorage storage;
  late int refreshes;

  void photoTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      server = _PhotoServer();
      storage = _TokenStorage('old');
      refreshes = 0;
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/v1/'))
        ..httpClientAdapter = _RefreshAdapter(() => refreshes++);
      TokenRefresher.current = TokenRefresher(dio: dio, tokenStorage: storage);
      debugNetworkImageHttpClientProvider = () => server;
      try {
        await body(tester);
      } finally {
        debugNetworkImageHttpClientProvider = null;
        TokenRefresher.current = null;
        dio.close(force: true);
      }
    });
  }

  Widget photo(String id) => SizedBox.square(
    dimension: 100,
    child: Image(
      key: ValueKey(id),
      image: AuthenticatedNetworkImageProvider(
        '/v1/photos/$id/image',
        size: DalmImageSize.thumb,
        tokenStorage: storage,
      ),
      errorBuilder: (_, _, _) => Text('broken $id'),
    ),
  );

  photoTest('받지 못한 사진은 위젯을 다시 그리지 않아도 다시 받는다', (tester) async {
    server.reply = (_) => HttpStatus.serviceUnavailable;
    await tester.pumpWidget(MaterialApp(home: photo('a')));
    await _settle(tester);
    expect(find.text('broken a'), findsOneWidget);
    expect(server.requests, hasLength(1));

    server.reply = (_) => HttpStatus.ok;
    AuthenticatedNetworkImageProvider.retryFailed();
    await _settle(tester);
    expect(find.text('broken a'), findsNothing);
    expect(_shown(tester), 1);
    expect(server.requests, hasLength(2));
    expect(refreshes, 0);

    // 이미 받은 사진은 다시 요청하지 않는다.
    AuthenticatedNetworkImageProvider.retryFailed();
    await _settle(tester);
    expect(server.requests, hasLength(2));
  });

  photoTest('다시 받지 못한 사진은 다음에 또 다시 받을 수 있다', (tester) async {
    server.reply = (_) => throw const SocketException('offline');
    await tester.pumpWidget(MaterialApp(home: photo('again')));
    await _settle(tester);
    AuthenticatedNetworkImageProvider.retryFailed();
    await _settle(tester);
    expect(find.text('broken again'), findsOneWidget);
    expect(server.requests, hasLength(2));

    server.reply = (_) => HttpStatus.ok;
    AuthenticatedNetworkImageProvider.retryFailed();
    await _settle(tester);
    expect(_shown(tester), 1);
    expect(tester.takeException(), isNull);
  });

  photoTest('당겨서 새로고침하면 깨진 사진을 다시 받는다', (tester) async {
    server.reply = (_) => HttpStatus.serviceUnavailable;
    // 새로고침해도 목록 데이터와 사진 주소는 그대로인 화면.
    await tester.pumpWidget(
      MaterialApp(
        home: DalmRefresh(
          onRefresh: () async {},
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [photo('pull')],
          ),
        ),
      ),
    );
    await _settle(tester);
    expect(find.text('broken pull'), findsOneWidget);

    server.reply = (_) => HttpStatus.ok;
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    await _settle(tester);
    expect(find.text('broken pull'), findsNothing);
    expect(_shown(tester), 1);
  });

  photoTest('토큰이 만료되면 한 번만 재발급해 사진을 모두 다시 받는다', (tester) async {
    server.reply = (token) =>
        token == 'Bearer new' ? HttpStatus.ok : HttpStatus.unauthorized;
    await tester.pumpWidget(
      MaterialApp(home: Column(children: [photo('x'), photo('y')])),
    );
    await _settle(tester);

    expect(_shown(tester), 2);
    expect(refreshes, 1);
    expect(storage.accessToken, 'new');
    expect(server.requests.map((request) => request.token), [
      'Bearer old',
      'Bearer old',
      'Bearer new',
      'Bearer new',
    ]);
  });

  photoTest('API 요청이 이미 재발급한 토큰이 있으면 그 토큰으로 다시 받는다', (tester) async {
    server.reply = (token) {
      if (token == 'Bearer newer') return HttpStatus.ok;
      storage.accessToken = 'newer';
      return HttpStatus.unauthorized;
    };
    await tester.pumpWidget(MaterialApp(home: photo('late')));
    await _settle(tester);
    expect(_shown(tester), 1);
    expect(refreshes, 0);
  });

  photoTest('재발급해도 거절되면 되풀이하지 않고 깨진 사진으로 둔다', (tester) async {
    server.reply = (_) => HttpStatus.unauthorized;
    await tester.pumpWidget(MaterialApp(home: photo('denied')));
    await _settle(tester);
    expect(find.text('broken denied'), findsOneWidget);
    expect(refreshes, 1);
    expect(server.requests, hasLength(2));
    expect(tester.takeException(), isNull);
  });

  photoTest('다시 받은 사진은 위젯이 다시 붙어도 깜빡이거나 또 요청하지 않는다', (tester) async {
    server.reply = (token) =>
        token == 'Bearer new' ? HttpStatus.ok : HttpStatus.unauthorized;
    await tester.pumpWidget(MaterialApp(home: photo('steady')));
    await _settle(tester);
    expect(_shown(tester), 1);

    // 감싼 겹이 바뀌면 Image가 새로 붙는다. 첫 프레임부터 사진이 있어야 한다.
    await tester.pumpWidget(MaterialApp(home: Center(child: photo('steady'))));
    expect(_shown(tester), 1);
    await _settle(tester);
    expect(server.requests, hasLength(2));
  });

  photoTest('화면을 떠난 사진은 다시 받지 않는다', (tester) async {
    server.reply = (_) => HttpStatus.serviceUnavailable;
    await tester.pumpWidget(MaterialApp(home: photo('gone')));
    await _settle(tester);
    await tester.pumpWidget(const SizedBox());
    AuthenticatedNetworkImageProvider.retryFailed();
    await _settle(tester);
    expect(server.requests, hasLength(1));
  });

  photoTest('다른 서버의 사진에는 토큰을 보내지도, 재발급하지도 않는다', (tester) async {
    server.reply = (_) => HttpStatus.unauthorized;
    await tester.pumpWidget(
      MaterialApp(
        home: Image(
          image: AuthenticatedNetworkImageProvider(
            'https://cdn.example.com/photo.jpg',
            size: DalmImageSize.thumb,
            tokenStorage: storage,
          ),
          errorBuilder: (_, _, _) => const Text('broken cdn'),
        ),
      ),
    );
    await _settle(tester);
    AuthenticatedNetworkImageProvider.retryFailed();
    await _settle(tester);
    expect(find.text('broken cdn'), findsOneWidget);
    expect(server.requests.map((request) => request.token), [null, null]);
    expect(refreshes, 0);
  });
}

/// 사진을 풀어 그릴 때까지 실제 시간을 조금씩 흘려보낸다.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }
}

int _shown(WidgetTester tester) => tester
    .widgetList<RawImage>(find.byType(RawImage))
    .where((raw) => raw.image != null)
    .length;

final class _TokenStorage implements TokenStorage {
  _TokenStorage(this.accessToken);

  String? accessToken;
  String? refreshToken = 'refresh';

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

/// 토큰 재발급 요청에 'new' 토큰을 준다.
final class _RefreshAdapter implements HttpClientAdapter {
  _RefreshAdapter(this.onRefresh);

  final VoidCallback onRefresh;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    expect(options.path, 'auth/refresh');
    onRefresh();
    return ResponseBody.fromString(
      jsonEncode({
        'data': {'access_token': 'new', 'refresh_token': 'refresh-2'},
        'error': null,
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// NetworkImage가 쓰는 만큼만 흉내 낸 사진 서버.
final class _PhotoServer extends Fake implements HttpClient {
  int Function(String? token) reply = (_) => HttpStatus.ok;
  final requests = <({Uri url, String? token})>[];

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _Request(this, url);
}

final class _Request extends Fake implements HttpClientRequest {
  _Request(this._server, this._url);

  final _PhotoServer _server;
  final Uri _url;

  @override
  final _RequestHeaders headers = _RequestHeaders();

  @override
  Future<HttpClientResponse> close() async {
    final token = headers.values['Authorization'];
    _server.requests.add((url: _url, token: token));
    return _Response(_server.reply(token));
  }
}

final class _RequestHeaders extends Fake implements HttpHeaders {
  final values = <String, String>{};

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    values[name] = '$value';
  }
}

final class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(this.statusCode);

  @override
  final int statusCode;

  @override
  int get contentLength => _png.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(_png).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);
