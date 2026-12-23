import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 보내기를 시도한 글과 그때 쓴 멱등키.
///
/// 서버는 같은 키로 온 요청에 글을 비교하지 않고 이미 저장한 엽서를 돌려주므로,
/// 키는 반드시 그 글과 함께 다닌다.
typedef PostcardSendAttempt = ({String content, String key, DateTime at});

final class PostcardDraft {
  const PostcardDraft({required this.text, this.attempt});

  final String text;

  /// 이 매칭에서 마지막으로 보내기를 시도한 글. 시도한 적이 없으면 null.
  final PostcardSendAttempt? attempt;
}

/// 아직 보내지 않은 엽서 글을 매칭마다 하나씩 기기에 둔다.
///
/// 초안은 거드는 기능이라, 저장소를 읽거나 쓰지 못해도 오류를 내지 않는다.
abstract final class PostcardDraftPreferences {
  static const key = 'dalm_postcard_drafts';

  /// 더는 쓸 수 없는 매칭의 초안이 쌓이지 않게, 최근 것만 정해진 기간 남긴다.
  static const maxCount = 20;
  static const maxAge = Duration(days: 30);

  static Future<PostcardDraft?> read(String matchId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final entry = _decode(preferences.getString(key))[matchId];
      return entry == null ? null : _toDraft(entry);
    } on Object {
      return null;
    }
  }

  /// 글을 저장한다. 빈 글이면 초안을 지운다.
  /// [attempt]를 주지 않으면 전에 저장한 시도를 그대로 둔다.
  static Future<void> save(
    String matchId,
    String text, {
    PostcardSendAttempt? attempt,
  }) => _update((drafts) {
    if (text.trim().isEmpty) {
      drafts.remove(matchId);
      return;
    }
    drafts[matchId] = {
      ...?drafts[matchId],
      'text': text,
      'saved_at': DateTime.now().millisecondsSinceEpoch,
      if (attempt != null) ...{
        'sent_text': attempt.content,
        'sent_key': attempt.key,
        'sent_at': attempt.at.millisecondsSinceEpoch,
      },
    };
  });

  static Future<void> remove(String matchId) =>
      _update((drafts) => drafts.remove(matchId));

  /// 다른 계정에 글이 남지 않게 모두 지운다. 로그아웃하거나 탈퇴할 때 쓴다.
  static Future<void> clear() => _update((drafts) => drafts.clear());

  static Future<void> _update(
    void Function(Map<String, Map<String, dynamic>> drafts) change,
  ) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final drafts = _decode(preferences.getString(key));
      change(drafts);
      if (drafts.isEmpty) {
        await preferences.remove(key);
        return;
      }
      final recent = drafts.entries.toList()
        ..sort((a, b) => _savedAt(b.value).compareTo(_savedAt(a.value)));
      await preferences.setString(
        key,
        jsonEncode(Map.fromEntries(recent.take(maxCount))),
      );
    } on Object {
      // 저장하지 못해도 엽서 쓰기와 보내기는 이어 간다.
    }
  }

  /// 기한이 지났거나 읽을 수 없는 초안은 빼고 돌려준다.
  static Map<String, Map<String, dynamic>> _decode(String? json) {
    if (json == null) return {};
    final oldest = DateTime.now().subtract(maxAge).millisecondsSinceEpoch;
    try {
      return {
        for (final MapEntry(:key, :value)
            in (jsonDecode(json) as Map<String, dynamic>).entries)
          if (value is Map<String, dynamic> &&
              value['text'] is String &&
              _savedAt(value) >= oldest)
            key: value,
      };
    } on Object {
      return {};
    }
  }

  static int _savedAt(Map<String, dynamic> entry) =>
      switch (entry['saved_at']) {
        final int value => value,
        _ => 0,
      };

  static PostcardDraft _toDraft(Map<String, dynamic> entry) => PostcardDraft(
    text: entry['text'] as String,
    attempt: switch (entry) {
      {
        'sent_text': final String content,
        'sent_key': final String key,
        'sent_at': final int at,
      } =>
        (
          content: content,
          key: key,
          at: DateTime.fromMillisecondsSinceEpoch(at),
        ),
      _ => null,
    },
  );
}
