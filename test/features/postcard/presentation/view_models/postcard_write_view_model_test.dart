import 'dart:async';

import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/postcard/data/providers/postcard_data_providers.dart';
import 'package:dalm/features/postcard/domain/entities/postcard.dart';
import 'package:dalm/features/postcard/domain/repositories/postcard_repository.dart';
import 'package:dalm/features/postcard/presentation/view_models/postcard_write_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('발송 중 중복 요청을 막고 같은 시도에는 하나의 멱등키를 사용한다', () async {
    final completer = Completer<Postcard>();
    final postcardRepository = _FakePostcardRepository(
      onSend: ({required content, required idempotencyKey, required matchId}) {
        return completer.future;
      },
    );
    final container = _createContainer(postcardRepository);
    addTearDown(container.dispose);

    final provider = postcardWriteViewModelProvider('match-1');
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    await container.read(provider.future);

    final notifier = container.read(provider.notifier);
    final firstSend = notifier.send('  안녕하세요  ');
    final duplicateResult = await notifier.send('안녕하세요');

    expect(duplicateResult, isNull);
    expect(postcardRepository.callCount, 1);
    expect(postcardRepository.contents, ['안녕하세요']);
    expect(postcardRepository.keys, ['fixed-idempotency-key']);

    completer.complete(_postcard());
    expect(await firstSend, isNotNull);
  });

  test('공백만 있는 내용은 발송하지 않는다', () async {
    final postcardRepository = _FakePostcardRepository(
      onSend: ({required content, required idempotencyKey, required matchId}) {
        return Future.value(_postcard());
      },
    );
    final container = _createContainer(postcardRepository);
    addTearDown(container.dispose);

    final provider = postcardWriteViewModelProvider('match-1');
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    await container.read(provider.future);

    final result = await container.read(provider.notifier).send('   ');

    expect(result, isNull);
    expect(postcardRepository.callCount, 0);
  });
}

ProviderContainer _createContainer(PostcardRepository postcardRepository) {
  return ProviderContainer(
    overrides: [
      matchRepositoryProvider.overrideWithValue(_FakeMatchRepository()),
      postcardRepositoryProvider.overrideWithValue(postcardRepository),
      idempotencyKeyGeneratorProvider.overrideWithValue(
        () => 'fixed-idempotency-key',
      ),
    ],
  );
}

final class _FakeMatchRepository implements MatchRepository {
  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    return MatchDetail(
      matchId: matchId,
      myPhoto: MatchPhoto(
        id: 'my-photo-1',
        imageUrl: '/images/mine.jpg',
        registeredAt: DateTime.utc(2026, 11, 30, 6),
        deleted: false,
      ),
      partnerPhoto: MatchPhoto(
        id: 'partner-photo-1',
        imageUrl: '/images/partner.jpg',
        registeredAt: DateTime.utc(2026, 11, 30, 6),
        deleted: false,
      ),
      partner: const MatchPartner(
        id: 'partner-1',
        nickname: '평범한 여행자 41',
        profileImageUrl: null,
      ),
    );
  }
}

typedef _SendHandler = Future<Postcard> Function({
  required String matchId,
  required String content,
  required String idempotencyKey,
});

final class _FakePostcardRepository implements PostcardRepository {
  _FakePostcardRepository({required this.onSend});

  final _SendHandler onSend;
  int callCount = 0;
  final List<String> contents = [];
  final List<String> keys = [];

  @override
  Future<Postcard> sendPostcard({
    required String matchId,
    required String content,
    required String idempotencyKey,
  }) {
    callCount++;
    contents.add(content);
    keys.add(idempotencyKey);

    return onSend(
      matchId: matchId,
      content: content,
      idempotencyKey: idempotencyKey,
    );
  }
}

Postcard _postcard() {
  return Postcard(
    id: 'postcard-1',
    matchId: 'match-1',
    sender: const PostcardUser(
      id: 'sender-1',
      nickname: '보낸 사람',
      profileImageUrl: null,
    ),
    receiver: const PostcardUser(
      id: 'receiver-1',
      nickname: '받는 사람',
      profileImageUrl: null,
    ),
    content: '안녕하세요',
    isRead: false,
    readAt: null,
    sentAt: DateTime.utc(2026, 11, 30, 6),
    momentThumbnailUrl: '/images/thumbnail.jpg',
  );
}
