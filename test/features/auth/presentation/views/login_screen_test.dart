import 'package:dalm/core/storage/token_storage_provider.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/auth/data/providers/auth_data_providers.dart';
import 'package:dalm/features/auth/presentation/views/login_screen.dart';
import 'package:dalm/features/auth/presentation/widgets/login_apple_button.dart';
import 'package:dalm/features/auth/presentation/widgets/login_kakao_button.dart';
import 'package:dalm/features/onboarding/data/providers/onboarding_data_providers.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/auth_fakes.dart';

const _requiredConsents = [
  '[필수] 만 14세 이상이에요',
  '[필수] 서비스 이용약관에 동의해요',
  '[필수] 개인정보 처리방침에 따른 개인정보 수집·이용에 동의해요',
  '[필수] 사진을 Google Gemini로 보내 AI 제목과 매칭 설명을 만드는 데 동의해요',
];

Future<void> _toggle(WidgetTester tester, String consent) async {
  await tester.ensureVisible(find.text(consent));
  await tester.tap(find.text(consent));
  await tester.pumpAndSettle();
}

Future<void> _agreeAndLogin(WidgetTester tester, Finder loginButton) async {
  await tester.ensureVisible(loginButton);
  await tester.tap(loginButton);
  await tester.pumpAndSettle();
  for (final consent in _requiredConsents) {
    await _toggle(tester, consent);
  }
  final continueButton = find.text('동의하고 로그인');
  await tester.ensureVisible(continueButton);
  await tester.tap(continueButton);
  await tester.pumpAndSettle();
}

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
    expect(find.text('1일째'), findsOneWidget);
    expect(find.text('7일째'), findsOneWidget);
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
    bool canContinue() =>
        tester.widget<FilledButton>(continueButton).onPressed != null;
    expect(canContinue(), isFalse);

    // 네 항목을 모두 표시해야만 로그인할 수 있다.
    for (final (index, consent) in _requiredConsents.indexed) {
      await _toggle(tester, consent);
      expect(canContinue(), index == _requiredConsents.length - 1);
    }
    // 어느 하나를 풀어도 다시 막힌다.
    for (final consent in _requiredConsents) {
      await _toggle(tester, consent);
      expect(canContinue(), isFalse, reason: consent);
      await _toggle(tester, consent);
      expect(canContinue(), isTrue, reason: consent);
    }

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

  testWidgets('동의 항목의 화살표로 약관과 개인정보 처리방침을 열어 볼 수 있다', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: LoginScreen(
            onTermsPressed: () => opened.add('terms'),
            onPrivacyPressed: () => opened.add('privacy'),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.byType(LoginKakaoButton));
    await tester.tap(find.byType(LoginKakaoButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('서비스 이용약관 열기'));
    await tester.tap(find.byTooltip('개인정보 처리방침 열기'));
    await tester.pumpAndSettle();

    expect(opened, ['terms', 'privacy']);
    // 문서를 열어 본 것만으로 동의한 것으로 치지 않는다.
    expect(find.byIcon(CupertinoIcons.checkmark_alt), findsNothing);
  });

  for (final language in ['ko', 'en', 'ja']) {
    testWidgets('$language: 작은 화면과 큰 글씨에서도 동의 창이 넘치지 않고 끝까지 내려간다', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: dalmSupportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const LoginScreen(),
          ),
        ),
      );
      // 테스트 글꼴은 실제보다 훨씬 넓어 뒤에 깔린 로그인 버튼 글이 넘칠 수 있다.
      // 여기서는 동의 창만 본다.
      tester.takeException();
      await tester.ensureVisible(find.byType(LoginKakaoButton));
      await tester.tap(find.byType(LoginKakaoButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final l10n = lookupAppLocalizations(Locale(language));
      for (final consent in [
        l10n.authLoginConsentAge,
        l10n.authLoginConsentTerms,
        l10n.authLoginConsentPrivacy,
        l10n.authLoginConsentGemini,
      ]) {
        await _toggle(tester, consent);
      }
      final continueButton = find.text(l10n.authLoginAgreeAndLogin);
      await tester.ensureVisible(continueButton);
      await tester.pumpAndSettle();
      expect(continueButton.hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.text(l10n.commonCancel));
      await tester.pumpAndSettle();
      expect(find.text(l10n.commonCancel).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('동의 항목은 낱말 중간에서 줄을 바꾸지 않는다', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    tester.takeException();
    await tester.ensureVisible(find.byType(LoginKakaoButton));
    await tester.tap(find.byType(LoginKakaoButton));
    await tester.pumpAndSettle();
    for (final consent in _requiredConsents) {
      expect(tester.widget(find.text(consent)), isA<DalmWordText>());
    }
  });

  testWidgets('표시한 동의를 가입 요청까지 그대로 넘긴다', (tester) async {
    final onboarding = FakeOnboardingRepository(
      error: serverError(500, 'INTERNAL_ERROR'),
    );
    final tokenStorage = MemoryTokenStorage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokenStorage),
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(tokenStorage, onboardingRequired: true),
          ),
          kakaoAuthRepositoryProvider.overrideWithValue(
            FakeKakaoAuthRepository(),
          ),
          onboardingRepositoryProvider.overrideWithValue(onboarding),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await _agreeAndLogin(tester, find.byType(LoginKakaoButton));

    final consents = onboarding.received.single;
    expect(consents.age14Confirmed, isTrue);
    expect(consents.serviceTermsAgreed, isTrue);
    expect(consents.privacyPolicyAgreed, isTrue);
    expect(find.text('카카오 로그인에 실패했어요. 다시 시도해주세요.'), findsOneWidget);
  });

  for (final (code, message) in [
    ('ACCOUNT_RESTRICTED', '현재 이용이 제한된 계정이에요.'),
    ('ACCOUNT_WITHDRAWN', '탈퇴 처리된 계정이에요.'),
  ]) {
    testWidgets('Apple 로그인도 $code 이유를 그대로 알려 준다', (tester) async {
      final tokenStorage = MemoryTokenStorage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(tokenStorage),
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(
                tokenStorage,
                loginError: serverError(403, code),
              ),
            ),
            appleAuthRepositoryProvider.overrideWithValue(
              FakeAppleAuthRepository(),
            ),
          ],
          child: MaterialApp(
            theme: ThemeData(platform: TargetPlatform.iOS),
            home: const LoginScreen(),
          ),
        ),
      );

      await _agreeAndLogin(tester, find.byType(LoginAppleButton));

      expect(find.text(message), findsOneWidget);
    });
  }
}
