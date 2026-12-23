import 'package:dalm/app/theme/dalm_theme.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/presentation/widgets/moment_gallery_tile.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// 줄바꿈은 글꼴 폭에 달려 있어서, 테스트 기본 글꼴(모든 글자가 정사각형)
// 대신 앱의 Pretendard로 잰다.
Future<void> _loadPretendard() async {
  final loader = FontLoader('Pretendard');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Pretendard-$weight.otf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadPretendard);

  testWidgets('탐색 중 카드는 서버가 주는 가장 긴 제목도 자르지 않는다', (tester) async {
    // 서버 제목 길이 상한은 영어 40자, 일본어 20자다(dalm-ai ai_title 프롬프트).
    // 'Light in the Alley After Rain'은 한 줄일 때 "Light in the Alley …"로
    // 잘리던 예전 개발용 제목이고, 'Pine Silhouettes against Sunset Glow'는
    // 실제 AI가 쓴 제목으로 좁은 칸에서는 네 줄이 필요하다.
    const titles = {
      'Light in the Alley After Rain': Locale('en'),
      'Pine Silhouettes against Sunset Glow': Locale('en'),
      'Afternoon Sunlight Through Dusty Windows': Locale('en'),
      '石垣の隙間にひっそりと咲いた小さな青い花': Locale('ja'),
    };
    // 순간 탭에서 가장 좁은 칸(320pt 화면의 가로 목록·전체 보기)과 17 Pro.
    for (final width in [134.0, 136.0, 163.0]) {
      for (final MapEntry(key: title, value: locale) in titles.entries) {
        await _pumpTile(
          tester,
          width: width,
          locale: locale,
          item: _searching(title),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(title),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: '$title @$width');
        expect(tester.takeException(), isNull);
      }
    }

    // 17 Pro에서는 글자 크기를 기본 범위의 가장 큰 값(1.353배)으로 키워도 실제
    // 제목들은 들어간다. 긴 낱말이 이어지는 제목은 다섯 줄이 필요해 끝이 준다.
    for (final (title, locale) in [
      ('Light in the Alley After Rain', const Locale('en')),
      ('Pine Silhouettes against Sunset Glow', const Locale('en')),
      ('石垣の隙間にひっそりと咲いた小さな青い花', const Locale('ja')),
    ]) {
      await _pumpTile(
        tester,
        width: 163,
        locale: locale,
        scale: 1.353,
        item: _searching(title, remainingDays: null),
      );
      final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
      expect(
        paragraph.didExceedMaxLines,
        isFalse,
        reason: '$title @163 x1.353',
      );
    }
  });

  testWidgets('제목이 길어 글자가 올라가면 그늘도 올라가 한 줄일 때만큼 어둡다', (tester) async {
    Future<double> shadeBehindDate(String title) async {
      await _pumpTile(
        tester,
        width: 136,
        locale: const Locale('en'),
        item: _searching(title),
      );
      final box = find.ancestor(
        of: find.text(title),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              (widget.decoration as BoxDecoration).gradient != null,
        ),
      );
      final gradient =
          (tester.widget<DecoratedBox>(box).decoration as BoxDecoration)
                  .gradient!
              as LinearGradient;
      final frame = tester.getRect(box);
      final date = tester.getRect(find.textContaining('Day 4'));
      return _alphaAt(gradient, (date.top - frame.top) / frame.height);
    }

    final one = await shadeBehindDate('Night Pond');
    // 한 줄 제목의 그늘은 예전 그대로다(날짜가 시작하는 곳에서 약 47%).
    expect(one, closeTo(.47, .02));
    final four = await shadeBehindDate('Pine Silhouettes against Sunset Glow');
    expect(four, closeTo(one, .01));
  });

  testWidgets('글자를 크게 키우면 탐색 중 카드는 카드 안에 들어가는 만큼만 줄을 쓴다', (tester) async {
    // 남은 날 줄(진행 막대)은 글자를 아주 크게 키우면 원래부터 넘쳐서 뺀다.
    const title = 'A Little Garden Hidden in the Stone Wall';
    for (final (scale, lines) in [
      (1.0, 4),
      (1.35, 4),
      (1.95, 3),
      (2.35, 2),
      (2.76, 1),
    ]) {
      await _pumpTile(
        tester,
        width: 136,
        locale: const Locale('en'),
        scale: scale,
        item: _searching(title, remainingDays: null),
      );
      expect(tester.widget<Text>(find.text(title)).maxLines, lines);
      final card = tester.getRect(find.byType(ClipRRect).first);
      final date = tester.getRect(find.text('Dec 12'));
      expect(date.top, greaterThanOrEqualTo(card.top), reason: '$scale');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('글자를 크게 키워도 발견 카드의 날짜가 엽서 표시를 덮지 않는다', (tester) async {
    // 320pt 화면의 발견 카드(폭 280)와 375pt 화면(폭 335). 영어 엽서 표시가 가장 길다.
    for (final (width, scales) in [
      (280.0, [1.0, 1.35, 1.95, 2.35]),
      (335.0, [1.0, 1.35, 1.95, 2.35, 2.76]),
    ]) {
      for (final scale in scales) {
        await _pumpTile(
          tester,
          width: width,
          locale: const Locale('en'),
          scale: scale,
          item: MomentSummary(
            photoId: 'photo-2',
            imageUrl: 'https://example.com/photo.jpg',
            status: MomentStatus.matched,
            registeredAt: DateTime.utc(2026, 12, 15),
            aiTitle: 'Fireworks Over the Castle on a Winter Night',
            postcardStatus: MomentPostcardStatus.notSent,
          ),
        );
        final label = tester.getRect(
          find
              .ancestor(
                of: find.text('Write a postcard'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final date = tester.getRect(find.text('Dec 15'));
        expect(
          date.top,
          greaterThanOrEqualTo(label.bottom),
          reason: '$width @$scale',
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('낭독 기능에서도 사진 카드를 눌러 열 수 있다', (tester) async {
    final semantics = tester.ensureSemantics();
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: DalmTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: dalmSupportedLocales,
        home: Center(
          child: SizedBox(
            width: 163,
            child: MomentGalleryTile(
              item: _searching('비가 그친 골목'),
              onTap: () => opened++,
            ),
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel(RegExp('비가 그친 골목')));
    expect(node, isSemantics(isButton: true, hasTapAction: true));
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.tap,
        viewId: tester.view.viewId,
        nodeId: node.id,
      ),
    );
    expect(opened, 1);
    semantics.dispose();
  });
}

MomentSummary _searching(String title, {int? remainingDays = 4}) =>
    MomentSummary(
      photoId: 'photo-1',
      imageUrl: 'https://example.com/photo.jpg',
      status: MomentStatus.searching,
      registeredAt: DateTime.utc(2026, 12, 12),
      remainingDays: remainingDays,
      aiTitle: title,
    );

Future<void> _pumpTile(
  WidgetTester tester, {
  required double width,
  required Locale locale,
  required MomentSummary item,
  double scale = 1,
}) async {
  // 앞 카드를 버리고 새로 그린다.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      theme: DalmTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: dalmSupportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: MomentGalleryTile(item: item, onTap: () {}),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 그라데이션의 세로 위치 [y](0~1)에서 검은색의 불투명도.
double _alphaAt(LinearGradient gradient, double y) {
  final stops = gradient.stops!;
  for (var i = 1; i < stops.length; i++) {
    if (y <= stops[i]) {
      final span = stops[i] - stops[i - 1];
      final t = span == 0 ? 1.0 : (y - stops[i - 1]) / span;
      return Color.lerp(gradient.colors[i - 1], gradient.colors[i], t)!.a;
    }
  }
  return gradient.colors.last.a;
}
