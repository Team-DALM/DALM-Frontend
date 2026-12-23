import 'package:flutter/widgets.dart';

/// 기기에서 움직임을 줄여 달라고 했는지.
///
/// [MediaQuery.disableAnimationsOf]는 안드로이드의 '애니메이션 삭제'만 알려 준다.
/// 아이폰의 '동작 줄이기'는 따로 물어야 한다.
bool prefersReducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
