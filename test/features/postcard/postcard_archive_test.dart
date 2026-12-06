import 'package:dalm/app/router/app_router.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('받은 엽서만 읽음 처리하고 보낸 엽서 탭도 상세로 연결한다', (tester) async {
    final repository = _ArchiveRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appInitialLocationProvider.overrideWithValue(AppRoutes.postcards),
          postcardRepositoryProvider.overrideWithValue(repository),
        ],
        child: const _App(),
      ),
    );
    await tester.pumpAndSettle();

    final appBar = find.byType(AppBar);
    expect(
      find.descendant(of: appBar, matching: find.text('DALM')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: appBar, matching: find.text('나의 엽서함')),
      findsOneWidget,
    );
    expect(find.text('나의 엽서함'), findsOneWidget);
    expect(find.textContaining('새 엽서'), findsOneWidget);
    await tester.tap(find.text('받은 엽서 본문'));
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    expect(repository.readIds, ['received']);

    await tester.tap(find.byTooltip('뒤로 가기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('새 엽서'), findsNothing);

    await tester.tap(find.text('보낸 엽서'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('보낸 엽서 본문'));
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    expect(repository.readIds, ['received']);
  });

  testWidgets('다음 페이지를 요청하고 기존 엽서를 유지한다', (tester) async {
    final repository = _ArchiveRepository(paginated: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appInitialLocationProvider.overrideWithValue(AppRoutes.postcards),
          postcardRepositoryProvider.overrideWithValue(repository),
        ],
        child: const _App(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('엽서 더 보기'));
    await tester.pumpAndSettle();

    expect(repository.receivedCursors, [null, 'next']);
    expect(find.text('받은 엽서 본문'), findsOneWidget);
    expect(find.text('다음 페이지 엽서 본문'), findsOneWidget);
    expect(find.text('엽서 더 보기'), findsNothing);
  });
}

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      MaterialApp.router(routerConfig: ref.watch(appRouterProvider));
}

class _ArchiveRepository implements PostcardRepository {
  _ArchiveRepository({this.paginated = false});
  final bool paginated;
  final readIds = <String>[];
  final receivedCursors = <String?>[];

  @override
  Future<PostcardPage> list(PostcardFolder folder, {String? cursor}) async {
    if (folder == PostcardFolder.received) receivedCursors.add(cursor);
    final firstPage =
        paginated && folder == PostcardFolder.received && cursor == null;
    return PostcardPage(
      items: [await detail(cursor == null ? folder.name : 'second')],
      nextCursor: firstPage ? 'next' : null,
    );
  }

  @override
  Future<Postcard> detail(String id) async => Postcard(
    id: id,
    sender: '보낸 사람',
    receiver: '받는 사람',
    content: switch (id) {
      'received' => '받은 엽서 본문',
      'second' => '다음 페이지 엽서 본문',
      _ => '보낸 엽서 본문',
    },
    isRead: readIds.contains(id),
    sentAt: DateTime(2026, 11, 30),
    thumbnailUrl: 'https://example.com/photo.jpg',
  );

  @override
  Future<Postcard> markRead(String id) async {
    readIds.add(id);
    return detail(id);
  }
}
