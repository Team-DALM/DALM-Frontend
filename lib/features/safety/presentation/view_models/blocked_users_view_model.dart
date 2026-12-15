import 'package:dalm/l10n/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/network_exception.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/network/dto/api_response_dto.dart';
import '../../../../core/network/execute_api_call.dart';

final class BlockedUser {
  const BlockedUser({
    required this.id,
    required this.nickname,
    required this.blockedAt,
  });

  final String id;
  final String nickname;
  final DateTime blockedAt;
}

final blockedUsersProvider =
    AsyncNotifierProvider.autoDispose<BlockedUsersViewModel, List<BlockedUser>>(
      BlockedUsersViewModel.new,
      retry: (_, _) => null,
    );

final class BlockedUsersViewModel extends AsyncNotifier<List<BlockedUser>> {
  final Set<String> _unblockingIds = {};

  @override
  Future<List<BlockedUser>> build() => _loadAll();

  Future<void> refresh() async {
    final users = await _loadAll();
    if (ref.mounted) state = AsyncData(users);
  }

  Future<void> unblock(String userId) async {
    if (!_unblockingIds.add(userId)) return;

    try {
      await executeApiCall(() async {
        final response = await ref
            .read(dioProvider)
            .delete<void>('blocks/${Uri.encodeComponent(userId)}');
        if (response.statusCode != 204) {
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: '사용자 차단 해제 응답이 올바르지 않습니다.',
          );
        }
      });

      if (!ref.mounted) return;
      final current = state.value;
      if (current != null) {
        state = AsyncData(
          current.where((user) => user.id != userId).toList(growable: false),
        );
      } else {
        await refresh();
      }
    } finally {
      _unblockingIds.remove(userId);
    }
  }

  Future<List<BlockedUser>> _loadAll() async {
    final dio = ref.read(dioProvider);
    final users = <BlockedUser>[];
    final visitedCursors = <String>{};
    String? cursor;

    do {
      final page = await executeApiCall(() async {
        final response = await dio.get<Map<String, dynamic>>(
          'blocks',
          queryParameters: {'size': 50, 'cursor': ?cursor},
        );
        final body = response.data;
        if (body == null) {
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: '차단 목록 응답이 비어 있습니다.',
          );
        }
        final envelope = ApiResponseDto<Map<String, dynamic>>.fromJson(body, (
          json,
        ) {
          if (json is! Map) {
            throw const FormatException('차단 목록 응답 형식이 올바르지 않습니다.');
          }
          return Map<String, dynamic>.from(json);
        });
        final data = envelope.data;
        if (!envelope.isSuccess || data == null) {
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: envelope.error?.message ?? '차단 목록을 불러오지 못했습니다.',
          );
        }
        return data;
      });

      final items = page['items'];
      if (items is! List) {
        throw const FormatException('차단 사용자 목록 형식이 올바르지 않습니다.');
      }
      users.addAll(items.map(_parseUser));

      final hasNext = page['has_next'] as bool? ?? false;
      cursor = hasNext ? page['next_cursor'] as String? : null;
      if (hasNext) {
        final nextCursor = cursor;
        if (nextCursor == null ||
            nextCursor.isEmpty ||
            !visitedCursors.add(nextCursor)) {
          throw const FormatException('차단 목록의 다음 페이지가 올바르지 않습니다.');
        }
      }
    } while (cursor != null);

    return users;
  }

  BlockedUser _parseUser(Object? value) {
    if (value is! Map) {
      throw const FormatException('차단 사용자 정보가 올바르지 않습니다.');
    }
    final item = Map<String, dynamic>.from(value);
    final rawUser = item['user'];
    if (rawUser is! Map) {
      throw const FormatException('차단 사용자 정보가 올바르지 않습니다.');
    }
    final user = Map<String, dynamic>.from(rawUser);
    return BlockedUser(
      id: user['id'] as String,
      nickname: user['nickname'] as String,
      blockedAt: DateTime.parse(item['blocked_at'] as String),
    );
  }

  static String messageFor(Object error) {
    final l10n = DalmL10n.current;
    if (error is! NetworkException) {
      return l10n.safetyBlockedUsersErrorGeneric;
    }
    return switch (error.statusCode) {
      400 || 422 => l10n.safetyBlockErrorCheckUser,
      403 => l10n.safetyBlockedUsersErrorForbidden,
      404 => l10n.safetyBlockedUsersErrorNotFound,
      _ => error.message,
    };
  }
}
