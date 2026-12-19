import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// 크롭한 사진의 RGBA 픽셀을 업로드용 JPEG로 인코딩합니다.
///
/// PNG는 사진에서 거의 압축되지 않아(1320×1650 기준 약 9MB) 느린 모바일 망에서
/// 업로드가 끊기므로 JPEG로 보냅니다. 서버는 JPEG를 받아 WebP로 변환합니다.
abstract final class PhotoJpegEncoder {
  static const int quality = 90;

  /// [rgbaBytes]는 `ui.ImageByteFormat.rawRgba`(premultiplied alpha) 형식입니다.
  /// 투명한 영역은 흰색 배경 위에 합성합니다.
  static Future<Uint8List> encode({
    required Uint8List rgbaBytes,
    required int width,
    required int height,
  }) {
    return Isolate.run(
      () => encodeSync(rgbaBytes: rgbaBytes, width: width, height: height),
    );
  }

  static Uint8List encodeSync({
    required Uint8List rgbaBytes,
    required int width,
    required int height,
  }) {
    final pixelCount = width * height;
    if (rgbaBytes.length != pixelCount * 4) {
      throw ArgumentError.value(
        rgbaBytes.length,
        'rgbaBytes',
        'Expected ${pixelCount * 4} bytes for ${width}x$height RGBA.',
      );
    }

    final rgbBytes = Uint8List(pixelCount * 3);
    for (var i = 0, j = 0; i < rgbaBytes.length; i += 4, j += 3) {
      // premultiplied 색상에 흰색 배경을 (255 - alpha)만큼 더함
      final background = 255 - rgbaBytes[i + 3];
      rgbBytes[j] = _clamp(rgbaBytes[i] + background);
      rgbBytes[j + 1] = _clamp(rgbaBytes[i + 1] + background);
      rgbBytes[j + 2] = _clamp(rgbaBytes[i + 2] + background);
    }

    final image = img.Image.fromBytes(
      width: width,
      height: height,
      bytes: rgbBytes.buffer,
      numChannels: 3,
    );
    return img.encodeJpg(image, quality: quality);
  }

  static int _clamp(int value) => value > 255 ? 255 : value;
}
