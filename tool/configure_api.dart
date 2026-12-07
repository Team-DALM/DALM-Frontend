import 'dart:io';

void main(List<String> args) {
  final release = args.length == 2 && args.first == '--release';
  if (args.length != 1 && !release) {
    stderr.writeln(
      'Usage: dart run tool/configure_api.dart [--release] <API_BASE_URL>',
    );
    exitCode = 64;
    return;
  }
  final uri = Uri.tryParse(args.last);
  if (uri == null ||
      !['http', 'https'].contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      !RegExp(r'^[a-zA-Z0-9.:-]+$').hasMatch(uri.host)) {
    stderr.writeln('Supply an HTTP(S) API URL without credentials or query.');
    exitCode = 64;
    return;
  }
  if (release && uri.scheme != 'https') {
    stderr.writeln('Release builds require an HTTPS API URL.');
    exitCode = 64;
    return;
  }
  final envFile = File('.env');
  final source = envFile.existsSync()
      ? envFile.readAsStringSync()
      : File('.env.example').readAsStringSync();
  if (release &&
      RegExp(
        r'^USE_FAKE_PHOTO_ANALYSIS\s*=\s*true\s*$',
        multiLine: true,
        caseSensitive: false,
      ).hasMatch(source)) {
    stderr.writeln('Disable mock photo analysis before configuring a release.');
    exitCode = 64;
    return;
  }
  final lines = source
      .split('\n')
      .where(
        (line) =>
            !line.startsWith('API_BASE_URL=') &&
            !line.startsWith('DALM_HTTP_HOST='),
      );
  final baseUrl = uri.toString().endsWith('/') ? '$uri' : '$uri/';
  final httpHost = uri.scheme == 'http' ? uri.host : 'localhost';
  envFile.writeAsStringSync(
    '${lines.join('\n').trimRight()}\n'
    'API_BASE_URL=$baseUrl\nDALM_HTTP_HOST=$httpHost\n',
  );
  stdout.writeln('API URL configured; existing login keys preserved.');
}
