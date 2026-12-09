import 'package:dalm/features/auth/presentation/views/login_screen.dart';
import 'package:dalm/features/auth/presentation/widgets/login_apple_button.dart';
import 'package:dalm/features/auth/presentation/widgets/login_kakao_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('로그인 화면에 필요한 콘텐츠를 표시한다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: LoginScreen(onTermsPressed: () {}, onPrivacyPressed: () {}),
        ),
      ),
    );

    expect(find.text('당신의 하루가\n나란해질 준비를 해요.'), findsOneWidget);
    expect(find.text('카카오 로그인'), findsOneWidget);
    expect(find.byType(LoginAppleButton), findsNothing);
    expect(find.text('로그인 전에 DALM의 '), findsOneWidget);
    expect(find.text('서비스 이용약관'), findsOneWidget);
    expect(find.text('개인정보 처리방침'), findsOneWidget);
    expect(find.text('DAY 1'), findsOneWidget);
    expect(find.text('DAY 7'), findsOneWidget);
  });

  testWidgets('iOS에서는 카카오 버튼 위에 Apple 로그인 버튼을 표시한다', (tester) async {
    var wasPressed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS),
          home: LoginScreen(
            onApplePressed: () {
              wasPressed = true;
            },
          ),
        ),
      ),
    );

    final appleButton = find.byType(LoginAppleButton);
    final kakaoButton = find.byType(LoginKakaoButton);

    expect(appleButton, findsOneWidget);
    expect(
      tester.getTopLeft(kakaoButton).dy - tester.getBottomLeft(appleButton).dy,
      11,
    );

    expect(find.text('Apple로 로그인'), findsOneWidget);
    await tester.ensureVisible(appleButton);
    await tester.tap(appleButton);

    await tester.pumpAndSettle();
    expect(wasPressed, isFalse);
    expect(find.text('서비스 이용 동의'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(wasPressed, isFalse);

    await tester.tap(appleButton);
    await tester.pumpAndSettle();
    final continueButton = find.widgetWithText(FilledButton, '동의하고 로그인');
    final termsConsent = find.widgetWithText(
      CheckboxListTile,
      '[필수] 서비스 이용약관에 동의해요',
    );
    final geminiConsent = find.widgetWithText(
      CheckboxListTile,
      '[필수] 사진을 Google Gemini로 보내 AI 제목과 매칭 설명을 만드는 데 동의해요',
    );
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(termsConsent);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(geminiConsent);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNotNull);

    await tester.tap(termsConsent);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(termsConsent);
    await tester.pumpAndSettle();
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(wasPressed, isTrue);
  });

  testWidgets('서비스 이용약관을 누르면 링크 콜백을 호출한다', (tester) async {
    var wasPressed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: LoginScreen(
            onTermsPressed: () {
              wasPressed = true;
            },
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('서비스 이용약관'));
    await tester.tap(find.text('서비스 이용약관'));

    expect(wasPressed, isTrue);
  });

  testWidgets('개인정보 처리방침을 누르면 링크 콜백을 호출한다', (tester) async {
    var wasPressed = false;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: LoginScreen(
            onPrivacyPressed: () {
              wasPressed = true;
            },
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('개인정보 처리방침'));
    await tester.tap(find.text('개인정보 처리방침'));

    expect(wasPressed, isTrue);
  });
}
