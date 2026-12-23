import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/widgets.dart';

import '../../app/theme/dalm_colors.dart';

/// 켜고 끄는 스위치. 두 기기에서 같은 모양을 쓴다.
///
/// 저장하는 동안 [onChanged]를 비우면 색은 그대로 두고 누르지 못하게만 한다.
class DalmSwitch extends StatelessWidget {
  const DalmSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isLocked = onChanged == null;
    // 저장 중에는 화면 읽기에도 누를 수 없다고 알린다. 손잡이가 움직이다 끊기지
    // 않게 위젯 구조는 그대로 둔다.
    return Semantics(
      container: isLocked,
      toggled: isLocked ? value : null,
      enabled: isLocked ? false : null,
      child: ExcludeSemantics(
        excluding: isLocked,
        child: AbsorbPointer(
          absorbing: isLocked,
          child: CupertinoSwitch(
            value: value,
            activeTrackColor: DalmColors.primaryAction,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      ),
    );
  }
}
