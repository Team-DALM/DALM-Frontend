import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// 개발용 빌드의 샘플 사진(`tool/preview_photos/*.jpg`)을 Dart 코드로 바꿔
/// `lib/dev/preview_photos.dart`에 쓴다.
///
/// 사진을 앱 assets에 넣으면 출시 빌드에도 들어간다. Dart 코드로 두면
/// `lib/main_dev.dart`만 이 파일을 불러오므로 출시 빌드(`lib/main.dart`)에는 들어가지 않는다.
///
/// 사진을 바꾸거나 더한 뒤 `dart run tool/generate_preview_photos.dart`를 실행한다.
Future<void> main() async {
  final photos =
      Directory('tool/preview_photos')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.toLowerCase().endsWith('.jpg'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  if (photos.isEmpty) {
    stderr.writeln('tool/preview_photos/에 jpg 사진이 없습니다.');
    exitCode = 1;
    return;
  }

  final output = StringBuffer()
    ..writeln('// 자동 생성 파일입니다. 직접 고치지 마세요.')
    ..writeln(
      '// 사진을 바꾼 뒤 `dart run tool/generate_preview_photos.dart`로 다시 만듭니다.',
    )
    ..writeln('//')
    ..writeln('// 개발용 빌드(lib/main_dev.dart)만 불러오므로 출시 빌드에는 들어가지 않습니다.')
    ..writeln()
    ..writeln('/// 파일 이름(확장자 제외) → JPEG를 base64로 바꾼 값.')
    ..writeln('const previewPhotoBase64 = <String, String>{');
  for (final photo in photos) {
    final name = photo.uri.pathSegments.last.replaceAll(
      RegExp(r'\.jpg$', caseSensitive: false),
      '',
    );
    final encoded = base64Encode(await photo.readAsBytes());
    final chunks = [
      for (var start = 0; start < encoded.length; start += _chunk)
        encoded.substring(start, min(start + _chunk, encoded.length)),
    ];
    output.writeln("  '$name':");
    for (final (index, chunk) in chunks.indexed) {
      final comma = index == chunks.length - 1 ? ',' : '';
      output.writeln("      '$chunk'$comma");
    }
  }
  output.writeln('};');

  final target = File('lib/dev/preview_photos.dart');
  await target.parent.create(recursive: true);
  await target.writeAsString(output.toString());
  await Process.run('dart', ['format', target.path]);
  stdout.writeln('${photos.length}장 → ${target.path}');
}

/// 한 줄에 넣는 base64 글자 수. 들여쓰기와 따옴표를 더해도 80자를 넘지 않게.
const _chunk = 72;
