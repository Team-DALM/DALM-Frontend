import 'package:dalm/l10n/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/network_exception.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/network/execute_api_call.dart';
import '../../../moment/data/providers/moment_data_providers.dart';
import '../../../moment/domain/entities/moment_status.dart';
import '../../../moment/domain/entities/moment_summary.dart';
import '../../../moment/domain/repositories/moment_repository.dart';
import '../../../postcard/data/dio_postcard_repository.dart';
import '../../../postcard/domain/postcard_repository.dart';

final class HiddenPostcardEntry {
  const HiddenPostcardEntry({required this.postcard, required this.folder});

  final Postcard postcard;
  final PostcardFolder folder;
}

final class HiddenItemsData {
  const HiddenItemsData({required this.moments, required this.postcards});

  final List<MomentSummary> moments;
  final List<HiddenPostcardEntry> postcards;
}

final hiddenItemsProvider =
    AsyncNotifierProvider.autoDispose<HiddenItemsViewModel, HiddenItemsData>(
      HiddenItemsViewModel.new,
      retry: (_, _) => null,
    );

final class HiddenItemsViewModel extends AsyncNotifier<HiddenItemsData> {
  @override
  Future<HiddenItemsData> build() => _load();

  Future<void> refresh() async {
    final data = await _load();
    if (ref.mounted) state = AsyncData(data);
  }

  void removeMoment(String matchId) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      HiddenItemsData(
        moments: current.moments
            .where((moment) => moment.matchId != matchId)
            .toList(growable: false),
        postcards: current.postcards,
      ),
    );
  }

  void removePostcard(String postcardId) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      HiddenItemsData(
        moments: current.moments,
        postcards: current.postcards
            .where((entry) => entry.postcard.id != postcardId)
            .toList(growable: false),
      ),
    );
  }

  Future<HiddenItemsData> _load() async {
    final momentsFuture = _loadAllHiddenMoments(
      ref.read(momentRepositoryProvider),
    );
    final postcardRepository = DioPostcardRepository(ref.read(dioProvider));
    final results = await Future.wait<Object>([
      momentsFuture,
      _loadAllHiddenPostcards(postcardRepository, PostcardFolder.received),
      _loadAllHiddenPostcards(postcardRepository, PostcardFolder.sent),
    ]);
    final moments = results[0] as List<MomentSummary>;
    final received = results[1] as List<Postcard>;
    final sent = results[2] as List<Postcard>;
    final postcards = [
      ...received.map(
        (postcard) => HiddenPostcardEntry(
          postcard: postcard,
          folder: PostcardFolder.received,
        ),
      ),
      ...sent.map(
        (postcard) => HiddenPostcardEntry(
          postcard: postcard,
          folder: PostcardFolder.sent,
        ),
      ),
    ]..sort((a, b) => b.postcard.sentAt.compareTo(a.postcard.sentAt));

    return HiddenItemsData(moments: moments, postcards: postcards);
  }

  /// 서버가 준 문구가 아니면 개발용 오류 내용 대신 안내 문구를 보여 준다.
  static String messageFor(Object error) => error is NetworkException
      ? error.message
      : DalmL10n.current.safetyHiddenErrorGeneric;
}

final updatePostcardVisibilityProvider =
    Provider<Future<void> Function(String, bool)>((ref) {
      final dio = ref.watch(dioProvider);

      return (postcardId, hidden) => executeApiCall(() async {
        final response = await dio.patch<Map<String, dynamic>>(
          'postcards/${Uri.encodeComponent(postcardId)}/visibility',
          data: {'hidden': hidden},
        );
        final data = response.data?['data'];

        if (data is! Map ||
            data['postcard_id'] != postcardId ||
            data['hidden'] != hidden) {
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: '엽서 숨김 상태 응답이 올바르지 않습니다.',
          );
        }
      });
    });

Future<List<MomentSummary>> _loadAllHiddenMoments(
  MomentRepository repository,
) async {
  final items = <MomentSummary>[];
  final visitedCursors = <String>{};
  String? cursor;

  do {
    final page = await repository.getMoments(
      status: MomentStatus.hidden,
      cursor: cursor,
      size: 50,
    );
    items.addAll(page.items.where((item) => item.matchId != null));
    cursor = page.hasNext ? page.nextCursor : null;
    if (cursor != null && !visitedCursors.add(cursor)) {
      throw FormatException(
        DalmL10n.current.safetyHiddenErrorMomentPagesRepeated,
      );
    }
  } while (cursor != null);

  return items;
}

Future<List<Postcard>> _loadAllHiddenPostcards(
  DioPostcardRepository repository,
  PostcardFolder folder,
) async {
  final items = <Postcard>[];
  final visitedCursors = <String>{};
  String? cursor;

  do {
    final page = await repository.listHidden(folder, cursor: cursor);
    items.addAll(page.items);
    cursor = page.nextCursor;
    if (cursor != null && !visitedCursors.add(cursor)) {
      throw FormatException(
        DalmL10n.current.safetyHiddenErrorPostcardPagesRepeated,
      );
    }
  } while (cursor != null);

  return items;
}
