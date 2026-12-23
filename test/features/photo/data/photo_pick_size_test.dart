import 'package:dalm/features/photo/data/datasources/photo_camera_data_source.dart';
import 'package:dalm/features/photo/data/datasources/photo_library_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  test('앨범과 카메라 모두 자르기에 넉넉한 크기까지만 줄여서 가져온다', () async {
    final picker = _Picker();
    await DevicePhotoLibraryDataSource(imagePicker: picker).selectPhoto();
    await DevicePhotoCameraDataSource(imagePicker: picker).takePhoto();

    expect(picker.requests.map((request) => request.source), [
      ImageSource.gallery,
      ImageSource.camera,
    ]);
    for (final (:source, :maxWidth, :maxHeight) in picker.requests) {
      // 12MP 사진(4032×3024)은 가로든 세로든 줄지 않는다.
      expect(maxWidth, greaterThanOrEqualTo(4032), reason: '$source');
      expect(maxHeight, greaterThanOrEqualTo(4032), reason: '$source');
      // 48MP 사진(8064×6048)은 펼친 크기가 절반 아래로 준다.
      final height = maxHeight!;
      final width = height * 8064 / 6048;
      expect(width, lessThan(maxWidth!));
      expect(width * height, lessThan(8064 * 6048 / 2));
      // 4:1 파노라마도 높이가 보내는 크기(1650px)를 채운다.
      expect(maxWidth / 4, greaterThanOrEqualTo(1650));
    }
  });
}

final class _Picker extends Fake implements ImagePicker {
  final requests =
      <({ImageSource source, double? maxWidth, double? maxHeight})>[];

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    requests.add((source: source, maxWidth: maxWidth, maxHeight: maxHeight));
    return null;
  }
}
