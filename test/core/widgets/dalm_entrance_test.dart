import 'package:dalm/core/widgets/dalm_entrance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('내용이 투명한 상태에서 시작해 다 나타나면 겹을 남기지 않는다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DalmEntrance(child: Text('내용'))),
    );

    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);

    await tester.pump(const Duration(milliseconds: 180));
    final halfway = tester.widget<Opacity>(find.byType(Opacity)).opacity;
    expect(halfway, greaterThan(0));
    expect(halfway, lessThan(1));

    await tester.pumpAndSettle();
    expect(find.byType(Opacity), findsNothing);
    expect(find.text('내용'), findsOneWidget);
  });

  testWidgets('동작 줄이기를 켜면 움직임 없이 바로 보여 준다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: DalmEntrance(child: Text('내용')),
        ),
      ),
    );

    expect(find.byType(Opacity), findsNothing);
    expect(find.text('내용'), findsOneWidget);
  });
}
