import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_app_bar.dart';
import '../../../../core/widgets/dalm_button.dart';
import '../../../../core/widgets/dalm_photo_frame.dart';

import 'photo_crop_page.dart';

class PhotoSelectionPage extends StatefulWidget {
  const PhotoSelectionPage({super.key, this.initialPhoto});

  final Uint8List? initialPhoto;

  @override
  State<PhotoSelectionPage> createState() => _PhotoSelectionPageState();
}

class _PhotoSelectionPageState extends State<PhotoSelectionPage> {
  final _picker = ImagePicker();
  Uint8List? _preview;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _preview = widget.initialPhoto;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _recoverSelection();
    }
  }

  Future<void> _recoverSelection() => _loadPhoto(() async {
    final result = await _picker.retrieveLostData();
    if (result.exception case final error?) throw error;
    return result.files?.firstOrNull;
  });

  Future<void> _loadPhoto(Future<XFile?> Function() select) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final file = await select();
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) throw const FormatException('Empty image');
      if (!mounted) return;
      await _adjust(bytes);
    } on PlatformException catch (error) {
      if (!mounted) return;
      final denied = error.code.contains('access');
      setState(
        () => _error = denied
            ? '기기 설정에서 카메라 또는 사진 접근을 허용해 주세요.'
            : '사진을 가져오지 못했어요. 다시 시도해 주세요.',
      );
    } catch (_) {
      if (mounted) setState(() => _error = '사진을 가져오지 못했어요. 다시 시도해 주세요.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _adjust(Uint8List photo) async {
    final adjusted = await Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(builder: (_) => PhotoCropPage(photo: photo)),
    );
    if (mounted && adjusted != null) setState(() => _preview = adjusted);
  }

  void _pick(ImageSource source) {
    _loadPhoto(
      () => _picker.pickImage(source: source, requestFullMetadata: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final cameraSupported =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return Scaffold(
      backgroundColor: DalmColors.background,
      appBar: const DalmAppBar(title: '오늘의 사진', showBackButton: true),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: preview == null
                    ? AspectRatio(
                        aspectRatio: 4 / 5,
                        child: Material(
                          color: DalmColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: _busy
                                ? null
                                : () => _pick(ImageSource.gallery),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add,
                                  color: DalmColors.secondaryAction,
                                ),
                                SizedBox(height: 12),
                                Text('사진 선택', style: DalmTypography.bodyBold),
                              ],
                            ),
                          ),
                        ),
                      )
                    : DalmPhotoFrame(
                        image: MemoryImage(preview),
                        semanticLabel: '선택한 사진 미리보기',
                      ),
              ),
            ),
            const SizedBox(height: 20),
            if (_busy) const LinearProgressIndicator(),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(error, style: DalmTypography.caption),
              ),
            if (cameraSupported)
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('카메라로 촬영하기'),
                onTap: _busy ? null : () => _pick(ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(preview == null ? '앨범에서 가져오기' : '다른 사진 고르기'),
              onTap: _busy ? null : () => _pick(ImageSource.gallery),
            ),
            if (preview != null) ...[
              ListTile(
                leading: const Icon(Icons.crop),
                title: const Text('사진 다시 맞추기'),
                onTap: _busy ? null : () => _adjust(preview),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  '선택한 사진을 4:5 비율로 미리 보고 있어요.',
                  textAlign: TextAlign.center,
                  style: DalmTypography.caption,
                ),
              ),
              const SizedBox(height: 20),
              DalmButton(
                label: '사진 선택 완료',
                onPressed: _busy
                    ? null
                    : () => Navigator.of(context).pop(preview),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
