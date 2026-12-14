import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/dalm_sheet.dart';
import '../view_models/moment_list_view_model.dart';
import '../moment_date.dart';
import '../../../../app/theme/dalm_radius.dart';

/// 순간들 맨 위의 머리말. 지금 보는 기간을 크게 적고, 누르면 기간을 고른다.
class MomentMonthFilter extends ConsumerWidget {
  const MomentMonthFilter({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(momentMonthProvider);
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => showDalmSheet<void>(
        context,
        useRootNavigator: true,
        builder: (_) => const _Sheet(),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 2, 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              month == null ? '전체 기간' : momentMonthLabel(month),
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textPrimary,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: DalmColors.textPrimary,
              size: 20,
            ),
          ],
        ),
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
    return DalmSheetFrame(
      title: '기간 선택',
      onClose: () => Navigator.pop(context),
      children: [
        const SizedBox(height: 4),
        const Divider(height: 1, color: DalmColors.border),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: '이전 연도',
              onPressed: year > 1 ? () => setState(() => year--) : null,
              icon: const Icon(Icons.chevron_left_rounded),
              color: DalmColors.textPrimary,
            ),
            Text(
              '$year년',
              style: DalmTypography.bodyBold.copyWith(
                fontSize: 15,
                color: DalmColors.textPrimary,
              ),
            ),
            IconButton(
              tooltip: '다음 연도',
              onPressed: year < today.year
                  ? () => setState(() => year++)
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
              color: DalmColors.textPrimary,
            ),
          ],
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, box) {
            final columns = MediaQuery.textScalerOf(context).scale(14) > 20
                ? 3
                : 4;
            return Wrap(
              spacing: 8,
              runSpacing: 6,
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
        const SizedBox(height: 14),
        const Divider(height: 1, color: DalmColors.border),
        DalmSheetRow(
          title: '전체 기간',
          onTap: () => choose(null),
          trailing: selected == null
              ? const Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: DalmColors.textPrimary,
                )
              : null,
        ),
      ],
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
          // 고른 달만 채우고, 나머지는 상자 없이 글자만 둔다.
          backgroundColor: active
              ? DalmColors.primaryAction
              : Colors.transparent,
          foregroundColor: active
              ? DalmColors.textInverse
              : DalmColors.textPrimary,
          disabledBackgroundColor: Colors.transparent,
          disabledForegroundColor: DalmColors.textDisabled,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: DalmRadius.smallShape,
        ),
        child: Text(
          '$month월',
          style: DalmTypography.body.copyWith(
            fontSize: 15,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
