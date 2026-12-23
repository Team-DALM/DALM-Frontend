import '../../domain/entities/moment_page.dart';
import '../../domain/entities/moment_summary.dart';

/// 순간 목록 화면에서 사용하는 상태.
///
/// 현재까지 불러온 목록과 다음 페이지 정보,
/// 추가 페이지 로딩 여부를 보관한다.
final class MomentListState {
  const MomentListState({
    required this.items,
    required this.hasNext,
    required this.isLoadingMore,
    this.nextCursor,
    this.totalCount,
    this.source,
  });

  /// 현재까지 불러온 전체 순간 목록
  final List<MomentSummary> items;

  /// 다음 페이지 존재 여부
  final bool hasNext;

  /// 다음 페이지 요청에 사용할 커서
  final String? nextCursor;
  final int? totalCount;

  /// 어느 계정과 월로 받은 목록인지. 바뀐 뒤의 화면에 앞의 목록을 쓰지 않게 한다.
  final Object? source;

  /// 다음 페이지를 불러오는 중인지 여부
  final bool isLoadingMore;

  /// 첫 API 응답으로 초기 화면 상태를 만든다.
  factory MomentListState.fromPage(MomentPage page, {Object? source}) {
    return MomentListState(
      items: List.unmodifiable(page.items),
      hasNext: page.hasNext,
      nextCursor: page.nextCursor,
      totalCount: page.totalCount,
      source: source,
      isLoadingMore: false,
    );
  }

  /// 기존 목록을 유지한 채 추가 로딩 상태로 변경한다.
  MomentListState startLoadingMore() {
    return MomentListState(
      items: items,
      hasNext: hasNext,
      nextCursor: nextCursor,
      totalCount: totalCount,
      source: source,
      isLoadingMore: true,
    );
  }

  /// 다음 페이지 결과를 기존 목록 뒤에 추가한다.
  MomentListState appendPage(MomentPage page) {
    return MomentListState(
      items: List.unmodifiable(
        {
          for (final item in [...items, ...page.items]) item.photoId: item,
        }.values,
      ),
      hasNext: page.hasNext,
      nextCursor: page.nextCursor,
      totalCount: page.totalCount,
      source: source,
      isLoadingMore: false,
    );
  }

  /// 추가 페이지 로딩 실패 시 기존 목록을 유지하고 로딩을 종료한다.
  MomentListState stopLoadingMore() {
    return MomentListState(
      items: items,
      hasNext: hasNext,
      nextCursor: nextCursor,
      totalCount: totalCount,
      source: source,
      isLoadingMore: false,
    );
  }
}
