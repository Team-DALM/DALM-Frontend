import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../core/widgets/dalm_button.dart';

class PhotoCropPage extends StatefulWidget {
  const PhotoCropPage({super.key, required this.photo});

  final Uint8List photo;

  @override
  State<PhotoCropPage> createState() => _PhotoCropPageState();
}

class _PhotoCropPageState extends State<PhotoCropPage> {
  final _cropKey = GlobalKey();
  final _transform = TransformationController();
  int _quarterTurns = 0;
  bool _saving = false;
  bool _ready = false;
  bool _decodeFailed = false;
  late final MemoryImage _image = MemoryImage(widget.photo);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready || _decodeFailed) return;
    precacheImage(
      _image,
      context,
      onError: (_, _) {
        if (mounted) setState(() => _decodeFailed = true);
      },
    ).then((_) {
      if (mounted && !_decodeFailed) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _rotate() {
    _transform.value = Matrix4.identity();
    setState(() => _quarterTurns = (_quarterTurns + 1) % 4);
  }

  Future<void> _confirm() async {
    if (_saving || !_ready) return;
    setState(() => _saving = true);
    ui.Image? cropped;
    try {
      final boundary = _cropKey.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) return;
      cropped = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
      final data = await cropped.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('사진을 내보내지 못했습니다.');
      if (mounted) {
        Navigator.of(
          context,
        ).pop(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('사진을 준비하지 못했어요. 다시 시도해 주세요.')),
        );
      }
    } finally {
      cropped?.dispose();
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DalmColors.primaryAction,
      appBar: AppBar(
        title: const Text('사진 맞추기'),
        backgroundColor: DalmColors.primaryAction,
        foregroundColor: DalmColors.textInverse,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        key: _cropKey,
                        child: InteractiveViewer(
                          transformationController: _transform,
                          maxScale: 4,
                          child: RotatedBox(
                            quarterTurns: _quarterTurns,
                            child: Image.memory(
                              widget.photo,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const ExcludeSemantics(
                        child: IgnorePointer(
                          child: CustomPaint(painter: _CropGrid()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _decodeFailed
                  ? '이 사진을 열 수 없어요. 다른 사진을 골라 주세요.'
                  : '사진을 확대하거나 움직여 4:5 프레임에 맞춰 주세요.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: DalmColors.textInverse),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: [
                TextButton.icon(
                  onPressed: _saving ? null : _rotate,
                  style: TextButton.styleFrom(
                    foregroundColor: DalmColors.textInverse,
                  ),
                  icon: const Icon(Icons.rotate_left),
                  label: const Text('회전'),
                ),
                TextButton.icon(
                  onPressed: _saving
                      ? null
                      : () {
                          _transform.value = Matrix4.identity();
                          setState(() => _quarterTurns = 0);
                        },
                  style: TextButton.styleFrom(
                    foregroundColor: DalmColors.textInverse,
                  ),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('초기화'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DalmButton(
              label: '사진 맞추기 완료',
              variant: DalmButtonVariant.accent,
              isLoading: _saving,
              onPressed: _ready ? _confirm : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _CropGrid extends CustomPainter {
  const _CropGrid();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x88FFFFFF)
      ..strokeWidth = 1;
    for (final fraction in [1 / 3, 2 / 3]) {
      final x = size.width * fraction;
      final y = size.height * fraction;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_CropGrid oldDelegate) => false;
}
