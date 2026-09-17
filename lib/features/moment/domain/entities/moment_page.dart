import 'moment_summary.dart';

final class MomentPage {
  const MomentPage({
    required this.items,
    required this.hasNext,
    this.nextCursor,
  });

  final List<MomentSummary> items;
  final bool hasNext;

  final String? nextCursor;
}
