import 'dart:io';

import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/pages/match_detail_page.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 사진 위의 날짜와 제목은 글자를 키우면 위로 올라간다. 앱 바에 가리면 읽을 수 없다.
/// 줄 수가 글꼴 폭에 달려 있어 앱의 글꼴을 불러와서 잰다.
void main() {
  setUpAll(() async {
    final loader = FontLoader('Pretendard');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final bytes = File('assets/fonts/Pretendard-$weight.otf')
          .readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  const phones = [
    (size: Size(375, 667), top: 20.0, bottom: 0.0),
    (size: Size(390, 844), top: 47.0, bottom: 34.0),
    (size: Size(393, 852), top: 59.0, bottom: 34.0),
  ];
  for (final language in ['ko', 'en', 'ja']) {
    testWidgets('$language: 글자를 키워도 날짜와 제목이 앱 바에 가리지 않는다', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final l10n = lookupAppLocalizations(Locale(language));

      for (final phone in phones) {
        for (final scale in [1.0, 1.3, 1.6, 2.0]) {
          for (final permission in [
            PostcardPermission.canSend,
            PostcardPermission.waitingForReply,
          ]) {
            tester.view
              ..physicalSize = phone.size
              ..padding = FakeViewPadding(top: phone.top, bottom: phone.bottom);
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              _app(Locale(language), scale: scale, permission: permission),
            );
            await tester.pumpAndSettle();

            final reason = '${phone.size} x$scale ${permission.name}';
            final headline = tester.getRect(
              find.text(l10n.matchDetailHeadline),
            );
            final date = tester.getRect(
              find.text(l10n.matchDetailFoundOn(dalmMonthDay(_matchedAt))),
            );
            final bar = tester.getRect(find.byType(DalmAppBar));
            expect(
              date.top,
              greaterThanOrEqualTo(bar.bottom - .5),
              reason: reason,
            );
            expect(
              headline.top,
              greaterThanOrEqualTo(date.bottom),
              reason: reason,
            );
            expect(tester.takeException(), isNull, reason: reason);
          }
        }
      }
    });
  }
}

final _matchedAt = DateTime(2026, 8, 6);

Widget _app(
  Locale locale, {
  required double scale,
  required PostcardPermission permission,
}) => ProviderScope(
  overrides: [
    matchRepositoryProvider.overrideWithValue(_Repository(permission)),
  ],
  child: MaterialApp(
    theme: DalmTheme.light,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: MatchDetailPage(
      matchId: 'match-1',
      onPostcardWrite: () {},
      onRate: () {},
      onReportPhoto: () {},
    ),
  ),
);

class _Repository implements MatchRepository {
  _Repository(this.permission);

  final PostcardPermission permission;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async =>
      MatchDetail.preview(
        id: matchId,
        myPhotoId: 'photo-1',
        myImageUrl: 'https://example.com/photo.jpg',
        partnerImageUrl: 'https://example.com/partner.jpg',
        similarityScores: const {
          'scene': .87,
          'object_action': .63,
          'composition': .2,
          'color': .09,
          'mood': .91,
        },
        explanation:
            '두 사진 모두 창가에 놓인 작은 물건과 부드러운 오후 빛이 중심이 되어, '
            '조용하고 따뜻한 분위기가 닮았어요.',
        matchedAt: _matchedAt,
        postcardPermission: permission,
      );
}
