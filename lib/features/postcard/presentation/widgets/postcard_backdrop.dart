import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';

/// 두 장면의 색이 번진 어두운 배경.
///
/// 봉투가 움직이는 동안에도 매번 흐리게 만들지 않도록, 작은 그림 한 장으로 한 번만
/// 만들어 늘려 쓴다. 사진이 없거나 받지 못하면 먹색 바탕만 남는다.
class PostcardBackdrop extends StatefulWidget {
  const PostcardBackdrop({super.key, this.photoUrls = const []});

  /// 왼쪽부터 놓을 사진. 한 장이면 화면 전체에 쓴다.
  final List<String> photoUrls;

  @override
  State<PostcardBackdrop> createState() => _PostcardBackdropState();
}

class _PostcardBackdropState extends State<PostcardBackdrop> {
  static const _canvas = Size(120, 260);
  static const _blur = 15.0;

  final _streams = <ImageStream, ImageStreamListener>{};
  final _photos = <int, ImageInfo>{};
  final _failed = <int>{};
  List<String>? _resolvedUrls;
  ui.Image? _colors;
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant PostcardBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolve();
  }

  @override
  void dispose() {
    _generation++;
    _stopListening();
    _colors?.dispose();
    super.dispose();
  }

  void _resolve() {
    final urls = widget.photoUrls;
    if (_resolvedUrls != null && _sameUrls(_resolvedUrls!, urls)) return;
    _resolvedUrls = [...urls];
    _generation++;
    _stopListening();
    final configuration = createLocalImageConfiguration(context);
    for (final (index, url) in urls.indexed) {
      final stream = AuthenticatedNetworkImageProvider(
        url,
        size: DalmImageSize.thumb,
      ).resolve(configuration);
      final listener = ImageStreamListener(
        (info, _) {
          _photos.remove(index)?.dispose();
          _photos[index] = info;
          _failed.remove(index);
          unawaited(_mix());
        },
        // 배경은 꾸밈이라, 받지 못한 자리는 먹색으로 둔다.
        onError: (_, _) {
          _failed.add(index);
          unawaited(_mix());
        },
      );
      _streams[stream] = listener;
      stream.addListener(listener);
    }
  }

  static bool _sameUrls(List<String> a, List<String> b) =>
      a.length == b.length &&
      a.indexed.every((entry) => b[entry.$1] == entry.$2);

  void _stopListening() {
    for (final MapEntry(key: stream, value: listener) in _streams.entries) {
      stream.removeListener(listener);
    }
    _streams.clear();
    for (final info in _photos.values) {
      info.dispose();
    }
    _photos.clear();
    _failed.clear();
  }

  Future<void> _mix() async {
    final count = _resolvedUrls?.length ?? 0;
    if (_photos.isEmpty || _photos.length + _failed.length < count) return;
    final generation = ++_generation;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & _canvas)
      ..saveLayer(
        Offset.zero & _canvas,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: _blur,
            sigmaY: _blur,
            tileMode: TileMode.clamp,
          ),
      );
    final width = _canvas.width / count;
    for (final MapEntry(key: index, value: info) in _photos.entries) {
      paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(width * index, 0, width, _canvas.height),
        image: info.image,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      );
    }
    canvas.restore();
    final picture = recorder.endRecording();
    final colors = await picture.toImage(
      _canvas.width.round(),
      _canvas.height.round(),
    );
    picture.dispose();
    if (!mounted || generation != _generation) {
      colors.dispose();
      return;
    }
    setState(() {
      _colors?.dispose();
      _colors = colors;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ColoredBox(
          color: DalmColors.darkBackground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedOpacity(
                opacity: colors == null ? 0 : 1,
                duration: const Duration(milliseconds: 300),
                child: colors == null
                    ? null
                    : RawImage(
                        image: colors,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, .58, 1],
                    colors: [
                      Color(0x2E11141B),
                      Color(0x8011141B),
                      Color(0xF011141B),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
