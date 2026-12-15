import 'dart:convert';
import 'dart:io';

import 'package:dalm/dev/preview_photos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('출시 빌드(lib/main.dart)는 개발용 샘플 사진 코드를 불러오지 않는다', () {
    final reached = _reachableFiles(File('lib/main.dart'));

    expect(reached, isNotEmpty);
    expect(reached.where((path) => path.startsWith('lib/dev/')), isEmpty);
    expect(reached, isNot(contains('lib/main_dev.dart')));
  });

  test('샘플 사진은 앱 assets에 넣지 않는다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec, isNot(contains('preview')));
  });

  test('생성된 사진 코드가 tool/preview_photos와 같다', () {
    final photos = Directory('tool/preview_photos')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.jpg'))
        .toList();

    expect(photos, isNotEmpty);
    expect(previewPhotoBase64.length, photos.length);
    for (final photo in photos) {
      final name = photo.uri.pathSegments.last.replaceAll('.jpg', '');
      expect(
        previewPhotoBase64[name],
        base64Encode(photo.readAsBytesSync()),
        reason:
            '$name: 사진을 바꿨다면 '
            '`dart run tool/generate_preview_photos.dart`를 실행하세요.',
      );
    }
  });
}

/// [entry]에서 import·export·part로 닿는 이 앱의 파일(`lib/...`)을 모두 모은다.
Set<String> _reachableFiles(File entry) {
  final root = Directory.current.uri;
  final reached = <String>{};
  final pending = [entry.absolute.uri];
  final directive = RegExp(
    r'^\s*(?:import|export|part)\s[^;]*;',
    multiLine: true,
  );
  final quoted = RegExp(r"'([^']+\.dart)'");

  while (pending.isNotEmpty) {
    final uri = pending.removeLast();
    final path = uri.path.substring(root.path.length);
    if (!reached.add(path)) continue;

    final source = File.fromUri(uri).readAsStringSync();
    for (final statement in directive.allMatches(source)) {
      for (final match in quoted.allMatches(statement[0]!)) {
        final target = match[1]!;
        if (target.startsWith('package:dalm/')) {
          pending.add(root.resolve('lib/${target.substring(13)}'));
        } else if (!target.contains(':')) {
          pending.add(uri.resolve(target));
        }
      }
    }
  }
  return reached;
}
