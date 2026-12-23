import 'dart:typed_data';

import 'package:dalm/features/photo/data/services/photo_jpeg_encoder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('RGBA 픽셀을 같은 해상도의 JPEG로 인코딩한다', () async {
    const width = 1320;
    const height = 1650;
    final rgba = Uint8List(width * height * 4);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = (y * width + x) * 4;
        rgba[i] = x * 255 ~/ width;
        rgba[i + 1] = y * 255 ~/ height;
        rgba[i + 2] = 128;
        rgba[i + 3] = 255;
      }
    }

    final jpeg = await PhotoJpegEncoder.encode(
      rgbaBytes: rgba,
      width: width,
      height: height,
    );

    // JPEG SOI 마커
    expect(jpeg.sublist(0, 2), [0xFF, 0xD8]);
    expect(jpeg.length, lessThan(rgba.length ~/ 4));

    final decoded = img.decodeJpg(jpeg)!;
    expect(decoded.width, width);
    expect(decoded.height, height);
  });

  test('투명한 픽셀은 흰색 배경으로 합성한다', () {
    final rgba = Uint8List.fromList(List.filled(8 * 8 * 4, 0));

    final decoded = img.decodeJpg(
      PhotoJpegEncoder.encodeSync(rgbaBytes: rgba, width: 8, height: 8),
    )!;
    final pixel = decoded.getPixel(4, 4);

    expect(pixel.r, greaterThan(245));
    expect(pixel.g, greaterThan(245));
    expect(pixel.b, greaterThan(245));
  });

  test('픽셀 수와 크기가 맞지 않으면 오류를 던진다', () {
    expect(
      () => PhotoJpegEncoder.encodeSync(
        rgbaBytes: Uint8List(10),
        width: 2,
        height: 2,
      ),
      throwsArgumentError,
    );
  });
}
