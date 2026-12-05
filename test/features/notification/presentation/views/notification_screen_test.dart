import 'package:dalm/features/notification/presentation/views/notification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('알림 목록과 읽지 않은 개수를 보여준다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: NotificationScreen()));

    expect(find.text('알림'), findsOneWidget);
    expect(find.byTooltip('뒤로 가기'), findsOneWidget);
    expect(find.text('모두 읽음'), findsOneWidget);
    expect(find.text('읽지 않은 알림'), findsOneWidget);
    expect(find.text('3개'), findsOneWidget);
    expect(find.text('새로운 닮은 순간을 발견했어요'), findsOneWidget);
    expect(find.text('탐색이 종료되었어요'), findsOneWidget);
  });

  testWidgets('안 읽은 알림만 필터링하고 모두 읽을 수 있다', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: NotificationScreen()));

    await tester.tap(find.text('안 읽은 알림만'));
    await tester.pump();

    expect(find.text('탐색이 종료되었어요'), findsNothing);

    await tester.tap(find.text('모두 읽음'));
    await tester.pump();

    expect(find.text('0개'), findsOneWidget);
    expect(find.text('읽지 않은 알림이 없어요.'), findsOneWidget);
  });
}
