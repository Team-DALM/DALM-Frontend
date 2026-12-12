import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../view_models/moment_list_view_model.dart';
import '../moment_date.dart';

class MomentMonthFilter extends ConsumerWidget {
  const MomentMonthFilter({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(momentMonthProvider);
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: month == null
            ? DalmColors.surface
            : DalmColors.secondaryAction.withValues(alpha: .1),
        foregroundColor: month == null
            ? DalmColors.textPrimary
            : DalmColors.secondaryAction,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: DalmColors.surfaceMuted,
        builder: (_) => const _Sheet(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today_outlined, size: 15),
          const SizedBox(width: 7),
          Text(
            month == null ? '전체 기간' : momentMonthLabel(month),
            style: DalmTypography.bodyBold,
          ),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        ],
      ),
    );
  }
}

class _Sheet extends ConsumerStatefulWidget {
  const _Sheet();

  @override
  ConsumerState<_Sheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_Sheet> {
  final today = momentDate(DateTime.now());
  late int year;

  @override
  void initState() {
    super.initState();
    final selected = ref.read(momentMonthProvider);
    year = selected == null ? today.year : int.parse(selected.substring(0, 4));
  }

  void choose(String? value) {
    ref.read(momentMonthProvider.notifier).select(value);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(momentMonthProvider);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '기간 선택',
                    style: DalmTypography.title.copyWith(fontSize: 21),
                  ),
                ),
                const CloseButton(),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: '이전 연도',
                  onPressed: year > 1 ? () => setState(() => year--) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text('$year년', style: DalmTypography.title),
                ),
                IconButton(
                  tooltip: '다음 연도',
                  onPressed: year < today.year
                      ? () => setState(() => year++)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, box) {
                final columns = MediaQuery.textScalerOf(context).scale(14) > 20
                    ? 3
                    : 4;
                return Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: [
                    for (int month = 1; month <= 12; month++)
                      SizedBox(
                        width: (box.maxWidth - 8 * (columns - 1)) / columns,
                        child: _monthButton(month, selected),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            const Divider(color: DalmColors.border),
            TextButton.icon(
              onPressed: () => choose(null),
              icon: Icon(
                selected == null
                    ? Icons.check_rounded
                    : Icons.calendar_month_outlined,
                size: 18,
              ),
              label: const Text('전체 기간'),
              style: TextButton.styleFrom(
                foregroundColor: DalmColors.textPrimary,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthButton(int month, String? selected) {
    final key =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
    final active = key == selected;
    final future = year == today.year && month > today.month;
    return Semantics(
      selected: active,
      child: TextButton(
        key: ValueKey(key),
        onPressed: future ? null : () => choose(key),
        style: TextButton.styleFrom(
          backgroundColor: active
              ? DalmColors.primaryAction
              : DalmColors.background,
          foregroundColor: active
              ? DalmColors.textInverse
              : DalmColors.textPrimary,
          disabledBackgroundColor: Colors.transparent,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text('$month월', style: DalmTypography.bodyBold),
      ),
    );
  }
}
