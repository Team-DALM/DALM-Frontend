import 'dart:io';

import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/moment/presentation/widgets/moment_detail_content.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('상세의 깨진 사진은 눌러서 다시 받는다', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final client = _OfflineClient();
    debugNetworkImageHttpClientProvider = () => client;
    try {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: dalmSupportedLocales,
          home: Scaffold(
            body: MomentDetailContent(
              moment: MomentSummary(
                photoId: 'photo',
                imageUrl: 'https://example.com/detail.jpg',
                status: MomentStatus.searching,
                registeredAt: DateTime.utc(2026, 12, 20),
                remainingDays: 4,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(client.requests, 1);
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(client.requests, 2);
      expect(tester.takeException(), isNull);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  });
}

final class _OfflineClient extends Fake implements HttpClient {
  int requests = 0;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    requests++;
    throw const SocketException('offline');
  }
}
