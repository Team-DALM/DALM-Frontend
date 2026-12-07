import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final uri = args.length == 1 ? Uri.tryParse(args.single) : null;
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      !const ['/v1', '/v1/'].contains(uri.path)) {
    stderr.writeln(
      'Usage: dart run tool/check_release_api.dart https://HOST/v1/',
    );
    exitCode = 64;
    return;
  }

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    for (final path in ['/health', '/ready']) {
      final target = uri.replace(path: path);
      final request = await client.getUrl(target);
      request.followRedirects = false;
      final response = await request.close().timeout(
        const Duration(seconds: 8),
      );
      await response
          .transform(utf8.decoder)
          .drain<void>()
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}', uri: target);
      }
      stdout.writeln('$path: OK');
    }
  } on Object catch (error) {
    stderr.writeln('Release API check failed: $error');
    exitCode = 1;
  } finally {
    client.close(force: true);
  }
}
