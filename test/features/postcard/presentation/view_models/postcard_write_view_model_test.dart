import 'dart:async';

import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/domain/repositories/match_repository.dart';
import 'package:dalm/features/match/presentation/view_models/match_detail_view_model.dart';
import 'package:dalm/features/postcard/data/postcard_draft_preferences.dart';
import 'package:dalm/features/postcard/data/providers/postcard_data_providers.dart';
import 'package:dalm/features/postcard/domain/entities/postcard.dart';
import 'package:dalm/features/postcard/domain/postcard_repository.dart'
    as archive;
import 'package:dalm/features/postcard/domain/repositories/postcard_repository.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart'
    as archive;
import 'package:dalm/features/postcard/presentation/view_models/postcard_write_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

  test('실패 뒤 같은 글은 같은 키로, 고친 글은 새 키로 보낸다', () async {
    final repository = _FakePostcardRepository.failing(_timeout);
    final container = _createContainer(repository, newKey: _countingKeys());
    addTearDown(container.dispose);
    final notifier = await _open(container);

    await notifier.send('처음 쓴 글');
    await notifier.send(' 처음 쓴 글 ');
    await notifier.send('고친 글');
    await notifier.send('고친 글');

    expect(repository.contents, ['처음 쓴 글', '처음 쓴 글', '고친 글', '고친 글']);
    expect(repository.keys, ['key-1', 'key-1', 'key-2', 'key-2']);
  });

  test('보내는 중에 앱이 꺼졌어도 같은 글은 같은 키로 다시 보낸다', () async {
    final before = _createContainer(
      _FakePostcardRepository.failing(_timeout),
      newKey: _countingKeys('before'),
    );
    await (await _open(before)).send('답을 못 받은 글');
    before.dispose();

    final repository = _FakePostcardRepository.failing(_timeout);
    final after = _createContainer(repository, newKey: _countingKeys('after'));
    addTearDown(after.dispose);
    final notifier = await _open(after);
    await notifier.send('답을 못 받은 글');
    await notifier.send('고친 글');

    expect(repository.keys, ['before-1', 'after-1']);
  });

  test('오래된 키는 같은 글이라도 다시 쓰지 않는다', () async {
    await PostcardDraftPreferences.save(
      'match-1',
      '어제 쓴 글',
      attempt: (
        content: '어제 쓴 글',
        key: 'old-key',
        at: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    );
    final repository = _FakePostcardRepository.failing(_timeout);
    final container = _createContainer(repository, newKey: _countingKeys());
    addTearDown(container.dispose);

    await (await _open(container)).send('어제 쓴 글');

    expect(repository.keys, ['key-1']);
  });

  test('보낸 뒤에는 초안을 지운다', () async {
    await PostcardDraftPreferences.save('match-1', '안녕하세요');
    final container = _createContainer(
      _FakePostcardRepository(
        onSend: ({
          required content,
          required idempotencyKey,
          required matchId,
        }) async => _postcard(),
      ),
    );
    addTearDown(container.dispose);

    final sent = await (await _open(container)).send('안녕하세요');

    expect(sent, isNotNull);
    expect(await PostcardDraftPreferences.read('match-1'), isNull);
  });

  test('앞서 보낸 엽서가 있다는 409면 대화를 다시 받고 쓴 글은 남긴다', () async {
    for (final code in [
      'POSTCARD_REPLY_NOT_RECEIVED',
      'POSTCARD_ALREADY_SENT',
    ]) {
      final matches = _FakeMatchRepository();
      final conversation = _FakeArchiveRepository();
      final container = _createContainer(
        _FakePostcardRepository.failing(_conflict(code)),
        matches: matches,
        archiveRepository: conversation,
      );
      final notifier = await _open(container);
      container.listen(matchDetailViewModelProvider('match-1'), (_, _) {});
      container.listen(
        archive.postcardConversationProvider('match-1'),
        (_, _) {},
      );
      await container.read(matchDetailViewModelProvider('match-1').future);
      await container.read(
        archive.postcardConversationProvider('match-1').future,
      );
      final detailRequests = matches.requests;
      final listRequests = conversation.requests;

      expect(await notifier.send('고친 글'), isNull);
      await container.read(matchDetailViewModelProvider('match-1').future);
      await container.read(
        archive.postcardConversationProvider('match-1').future,
      );

      expect(matches.requests, detailRequests + 1, reason: code);
      expect(conversation.requests, listRequests * 2, reason: code);
      final state = container
          .read(postcardWriteViewModelProvider('match-1'))
          .requireValue;
      expect(state.sendErrorMessage, contains('앞서 보낸 엽서가 이미 전해졌어요'));
      expect(state.sendErrorAction, PostcardSendErrorAction.viewSent);
      expect(state.isSending, isFalse);
      expect(
        (await PostcardDraftPreferences.read('match-1'))?.text,
        '고친 글',
        reason: code,
      );
      container.dispose();
    }
  });

  test('실패한 까닭을 서버 코드에 맞게 알린다', () async {
    for (final (error, message, action) in [
      (
        _conflict('POSTCARD_ORDER_NOT_ALLOWED'),
        '사진을 먼저 남긴 상대가 엽서를 건넬 차례예요.',
        null,
      ),
      (_conflict('USER_BLOCKED'), '지금은 엽서를 보낼 수 없어요', null),
      (
        const NetworkException(
          type: NetworkExceptionType.badResponse,
          message: '욕설이나 비속어를 빼고 다시 보내주세요.',
          statusCode: 422,
          code: 'POSTCARD_PROFANITY_NOT_ALLOWED',
        ),
        '욕설이나 비속어를 빼고 다시 보내주세요.',
        null,
      ),
      (_timeout, '응답 시간 초과', PostcardSendErrorAction.retry),
    ]) {
      final container = _createContainer(
        _FakePostcardRepository.failing(error),
      );
      await (await _open(container)).send('안녕하세요');
      final state = container
          .read(postcardWriteViewModelProvider('match-1'))
          .requireValue;
      expect(state.sendErrorMessage, message);
      expect(state.sendErrorAction, action, reason: message);
      container.dispose();
    }
  });

  test('보내는 중에 화면을 나갔다 다시 열어도 두 번 보내지 않고 결과를 받는다', () async {
    final completer = Completer<Postcard>();
    final repository = _FakePostcardRepository(
      onSend: ({required content, required idempotencyKey, required matchId}) =>
          completer.future,
    );
    final container = _createContainer(repository);
    addTearDown(container.dispose);
    final provider = postcardWriteViewModelProvider('match-1');

    final screen = container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final sending = container.read(provider.notifier).send('안녕하세요');
    screen.close();
    await container.pump();

    final reopened = container.listen(provider, (_, _) {});
    expect(reopened.read().value?.isSending, isTrue);
    expect(await container.read(provider.notifier).send('안녕하세요'), isNull);
    expect(repository.callCount, 1);

    completer.complete(_postcard());
    await sending;
    expect(reopened.read().value?.sentPostcard?.id, 'postcard-1');
    expect(await PostcardDraftPreferences.read('match-1'), isNull);

    // 결과를 받은 뒤 화면이 닫히면 상태도 버려, 다음 차례에는 새로 시작한다.
    reopened.close();
    await container.pump();
    expect(container.exists(provider), isFalse);
  });
}

const _timeout = NetworkException(
  type: NetworkExceptionType.receiveTimeout,
  message: '응답 시간 초과',
);

NetworkException _conflict(String code) => NetworkException(
  type: NetworkExceptionType.badResponse,
  message: '서버 문구',
  statusCode: 409,
  code: code,
);

IdempotencyKeyGenerator _countingKeys([String prefix = 'key']) {
  var count = 0;
  return () => '$prefix-${++count}';
}

Future<PostcardWriteViewModel> _open(ProviderContainer container) async {
  final provider = postcardWriteViewModelProvider('match-1');
  container.listen(provider, (_, _) {});
  await container.read(provider.future);
  return container.read(provider.notifier);
}

ProviderContainer _createContainer(
  PostcardRepository postcardRepository, {
  IdempotencyKeyGenerator? newKey,
  _FakeMatchRepository? matches,
  archive.PostcardRepository? archiveRepository,
}) {
  return ProviderContainer(
    overrides: [
      matchRepositoryProvider.overrideWithValue(
        matches ?? _FakeMatchRepository(),
      ),
      postcardRepositoryProvider.overrideWithValue(postcardRepository),
      if (archiveRepository != null)
        archive.postcardRepositoryProvider.overrideWithValue(archiveRepository),
      idempotencyKeyGeneratorProvider.overrideWithValue(
        newKey ?? () => 'fixed-idempotency-key',
      ),
    ],
  );
}

final class _FakeArchiveRepository implements archive.PostcardRepository {
  int requests = 0;

  @override
  Future<archive.PostcardPage> list(
    archive.PostcardFolder folder, {
    String? cursor,
    String? matchId,
  }) async {
    requests++;
    return const archive.PostcardPage(items: []);
  }

  @override
  Future<archive.Postcard> detail(String id) => throw UnimplementedError();

  @override
  Future<archive.Postcard> markRead(String id) => throw UnimplementedError();
}

final class _FakeMatchRepository implements MatchRepository {
  int requests = 0;

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    requests++;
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

  _FakePostcardRepository.failing(Object error)
    : onSend = (({
        required content,
        required idempotencyKey,
        required matchId,
      }) async => throw error);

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
