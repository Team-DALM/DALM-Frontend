import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 안드로이드 폰을 세로로만 쓰게 한다. 태블릿은 돌릴 수 있게 둔다.
///
/// 화면이 세로에 맞춰져 있어, 폰을 눕히면 엽서 글쓰기 칸이 거의 사라진다.
/// 아이폰과 아이패드는 `Info.plist`의 방향 설정이 같은 일을 하므로 건드리지 않는다.
/// 접는 폰은 펼치면 태블릿처럼 넓어지므로 창 크기가 바뀔 때마다 다시 본다.
class PhonePortraitLock extends StatefulWidget {
  const PhonePortraitLock({super.key, required this.child});

  final Widget child;

  @override
  State<PhonePortraitLock> createState() => _PhonePortraitLockState();
}

class _PhonePortraitLockState extends State<PhonePortraitLock> {
  /// 안드로이드가 태블릿으로 보는 가장 짧은 변의 길이.
  static const _tabletShortestSide = 600.0;

  bool? _isPhone;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (defaultTargetPlatform != TargetPlatform.android) return;

    final size = MediaQuery.sizeOf(context);
    if (size.isEmpty) return;

    final isPhone = size.shortestSide < _tabletShortestSide;
    if (isPhone == _isPhone) return;
    _isPhone = isPhone;
    unawaited(
      SystemChrome.setPreferredOrientations([
        if (isPhone) DeviceOrientation.portraitUp,
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
