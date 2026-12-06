import 'moment_summary.dart';

final class MomentPage {
  const MomentPage({
    required this.items,
    required this.hasNext,
    this.nextCursor,
    this.totalCount,
  });

  final List<MomentSummary> items;
  final bool hasNext;

  final String? nextCursor;
  final int? totalCount;
}
