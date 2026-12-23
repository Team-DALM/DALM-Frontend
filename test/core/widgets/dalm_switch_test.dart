import 'package:dalm/core/widgets/dalm_switch.dart';
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(ValueChanged<bool>? onChanged) => MaterialApp(
    home: Scaffold(
      body: Center(child: DalmSwitch(value: true, onChanged: onChanged)),
    ),
  );

  testWidgets('저장하는 동안에는 화면 읽기에도 누를 수 없다고 알린다', (tester) async {
    final changes = <bool>[];
    await tester.pumpWidget(app(changes.add));
    expect(
      tester.getSemantics(find.byType(CupertinoSwitch)),
      isSemantics(
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    final state = tester.state(find.byType(CupertinoSwitch));
    await tester.tap(find.byType(DalmSwitch));
    expect(changes, [false]);

    await tester.pumpWidget(app(null));
    expect(
      tester.getSemantics(find.byType(DalmSwitch)),
      isSemantics(
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    // 손잡이가 움직이던 중이어도 이어지도록 같은 스위치를 그대로 쓴다.
    expect(tester.state(find.byType(CupertinoSwitch)), same(state));
    await tester.tap(find.byType(DalmSwitch), warnIfMissed: false);
    expect(changes, [false]);
  });
}
