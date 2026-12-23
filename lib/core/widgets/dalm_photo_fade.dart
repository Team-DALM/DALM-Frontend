import 'package:flutter/widgets.dart';

import '../accessibility/reduced_motion.dart';

/// 사진이 도착하면 툭 나타나지 않고 서서히 보이게 한다.
///
/// [Image.frameBuilder]에 그대로 넣는다. 이미 받아 둔 사진은 바로 보인다.
/// 받는 동안 보일 바탕색은 사진 뒤에 따로 깔아 둔다.
Widget dalmPhotoFade(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) {
  if (wasSynchronouslyLoaded || prefersReducedMotion(context)) return child;
  return AnimatedOpacity(
    opacity: frame == null ? 0 : 1,
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOut,
    // 받는 동안에도 사진 설명은 읽을 수 있게 둔다.
    alwaysIncludeSemantics: true,
    child: child,
  );
}
