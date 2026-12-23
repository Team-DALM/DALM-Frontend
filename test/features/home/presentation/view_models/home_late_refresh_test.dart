import 'dart:async';

import 'package:dalm/features/home/data/providers/home_data_providers.dart';
import 'package:dalm/features/home/domain/entities/home_overview.dart';
import 'package:dalm/features/home/domain/entities/home_searching_moment.dart';
import 'package:dalm/features/home/domain/repositories/home_repository.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _PendingHomeRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = _PendingHomeRepository();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [homeRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(homeViewModelProvider, (_, _) {});
    repository.requests[0].complete(_home(searching: ['지운 사진', '남은 사진']));
    await pumpEventQueue();
  });

  List<String> shown() => [
    for (final moment
        in container.read(homeViewModelProvider).requireValue.searchingMoments)
      moment.id,
  ];

  test('사진을 지우기 전에 떠난 요청이 늦게 와도 지운 사진이 되살아나지 않는다', () async {
    final late = container.read(homeViewModelProvider.notifier).refresh();
    container.invalidate(homeViewModelProvider);
    await pumpEventQueue();
    repository.requests[2].complete(_home(searching: ['남은 사진']));
    await pumpEventQueue();
    expect(shown(), ['남은 사진']);

    repository.requests[1].complete(_home(searching: ['지운 사진', '남은 사진']));
    await late;
    await pumpEventQueue();

    expect(shown(), ['남은 사진']);
  });

  test('서버 내용이 바뀐 뒤에는 앞서 떠난 요청을 기다렸다가 한 번 더 받는다', () async {
    final notifier = container.read(homeViewModelProvider.notifier);
    unawaited(notifier.refresh());
    final changed = notifier.refreshAfterChange();
    await pumpEventQueue();
    expect(repository.requests, hasLength(2));

    repository.requests[1].complete(_home(searching: ['지운 사진', '남은 사진']));
    await pumpEventQueue();
    expect(repository.requests, hasLength(3));
    repository.requests[2].complete(_home(searching: ['남은 사진']));
    await changed;

    expect(shown(), ['남은 사진']);
  });

  test('어제 다 쓴 등록 횟수를 오늘까지 이어 쓰지 않는다', () {
    final today = _home(
      canRegister: false,
      failed: {HomeSection.today},
    ).keepingLoadedFrom(_home(canRegister: false));

    expect(today.failedSections, {HomeSection.today});
  });

  test('사진을 올릴 수 있던 상태는 다시 받지 못해도 그대로 둔다', () {
    final today = _home(
      canRegister: false,
      failed: {HomeSection.today},
    ).keepingLoadedFrom(_home());

    expect(today.failedSections, isEmpty);
    expect(today.canRegister, isTrue);
  });
}

HomeOverview _home({
  List<String> searching = const [],
  bool canRegister = true,
  Set<HomeSection> failed = const {},
}) => HomeOverview(
  canRegister: canRegister,
  todayPhoto: null,
  searchingMoments: [
    for (final id in searching)
      HomeSearchingMoment(
        id: id,
        imageUrl: 'https://example.com/$id.jpg',
        aiTitle: id,
        registeredAt: DateTime.utc(2026, 12, 20),
        searchExpiresAt: null,
        remainingDays: 3,
      ),
  ],
  recentMatch: null,
  unviewedMatchCount: 0,
  failedSections: failed,
);

class _PendingHomeRepository implements HomeRepository {
  final requests = <Completer<HomeOverview>>[];

  @override
  Future<HomeOverview> getHomeOverview() {
    requests.add(Completer());
    return requests.last.future;
  }
}
