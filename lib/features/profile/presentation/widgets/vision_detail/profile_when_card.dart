import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_line.dart';
import 'package:dalm/app/theme/dalm_profile_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/features/moment/domain/entities/moment_summary.dart';
import 'package:dalm/features/profile/presentation/widgets/vision_detail/profile_vision_section.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 자주 올린 때. 가로는 요일, 세로는 하루를 넷으로 나눈 때이고
/// 점 하나가 사진 한 장이다. 가장 잦은 때의 점만 먹색으로 그린다.
class ProfileWhenCard extends StatelessWidget {
  const ProfileWhenCard({super.key, required this.records});

  /// 서버가 고른 그 달의 기록. 서버는 한국 시각으로 달을 나누므로, 기기 시각의
  /// 달로 다시 거르지 않는다. 거르면 다른 시간대에서 달 끝의 사진이 빠진다.
  final List<MomentSummary> records;

  /// 여섯 시간씩 나눈 때. 문구의 select 값이다.
  static const _periods = ['night', 'morning', 'afternoon', 'evening'];

  static const _rowHeight = 38.0;

  /// `[때][요일]`별 장수. 요일은 일요일이 0이다.
  List<List<int>> _count() {
    final counts = [for (final _ in _periods) List.filled(7, 0)];
    for (final record in records) {
      final date = record.registeredAt.toLocal();
      counts[date.hour ~/ 6][date.weekday % 7]++;
    }
    return counts;
  }

  /// 혼자 가장 많은 자리. 두 장이 안 되거나 같은 수가 여럿이면 없다.
  static int? _single(List<int> values) {
    final max = values.reduce((a, b) => a > b ? a : b);
    if (max < 2 || values.where((value) => value == max).length > 1) {
      return null;
    }
    return values.indexOf(max);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counts = _count();
    final cells = [for (final row in counts) ...row];
    final total = cells.reduce((a, b) => a + b);
    if (total == 0) {
      return ProfileVisionSection(
        label: l10n.profileWhenTitle,
        note: l10n.profileWhenEmpty,
      );
    }

    // 한 칸이 절반 이상이면 요일과 때를 함께, 아니면 때나 요일 하나만
    // 말한다. 매일 저녁에 올린 달을 한 장 차이로 '월요일 저녁'이라 하지 않는다.
    int? topPeriod;
    int? topWeekday;
    if (_single(cells) case final cell? when cells[cell] * 2 >= total) {
      topPeriod = cell ~/ 7;
      topWeekday = cell % 7;
    } else if (_single([for (final row in counts) row.reduce((a, b) => a + b)])
        case final period?) {
      topPeriod = period;
    } else if (_single([
          for (var day = 0; day < 7; day++)
            counts.fold(0, (sum, row) => sum + row[day]),
        ])
        case final weekday?) {
      topWeekday = weekday;
    }
    final statement = switch ((topWeekday, topPeriod)) {
      (final day?, final period?) => l10n.profileWhenPeak(
        '$day',
        _periods[period],
      ),
      (null, final period?) => l10n.profileWhenPeakPeriod(_periods[period]),
      (final day?, null) => l10n.profileWhenPeakWeekday('$day'),
      (null, null) => l10n.profileWhenNoPeak,
    };
    final hasTop = topPeriod != null || topWeekday != null;

    return ProfileVisionSection(
      label: l10n.profileWhenTitle,
      statement: statement,
      note: l10n.profileWhenNote,
      child: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Semantics(
          container: true,
          label: [
            for (final (period, row) in counts.indexed)
              for (final (day, count) in row.indexed)
                if (count > 0)
                  l10n.profileWhenCellSemantics(
                    '$day',
                    _periods[period],
                    count,
                  ),
          ].join(', '),
          child: ExcludeSemantics(
            // 표 안의 이름은 점과 줄을 맞춰야 해서 아주 크게는 키우지 않는다.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Table(
                columnWidths: const {0: IntrinsicColumnWidth()},
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      const SizedBox.shrink(),
                      for (var day = 0; day < 7; day++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _Name(
                              l10n.profileWeekdayShort('$day'),
                              isTop: day == topWeekday,
                            ),
                          ),
                        ),
                    ],
                  ),
                  for (final (period, row) in counts.indexed)
                    TableRow(
                      decoration: const BoxDecoration(
                        border: Border(top: DalmLine.side),
                      ),
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: _rowHeight,
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 1,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: _Name(
                                l10n.profileWhenPeriod(_periods[period]),
                                isTop: period == topPeriod,
                              ),
                            ),
                          ),
                        ),
                        for (final (day, count) in row.indexed)
                          _Dots(
                            count: count,
                            isTop:
                                hasTop &&
                                (topPeriod == null || topPeriod == period) &&
                                (topWeekday == null || topWeekday == day),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 표의 요일과 때 이름.
class _Name extends StatelessWidget {
  const _Name(this.text, {required this.isTop});

  final String text;
  final bool isTop;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.visible,
    style: DalmTypography.body.copyWith(
      fontSize: 13,
      height: 18 / 13,
      fontWeight: isTop ? FontWeight.w600 : FontWeight.w400,
      color: isTop ? DalmColors.textPrimary : DalmColors.textWarm,
    ),
  );
}

/// 한 칸의 사진 수만큼 찍는 점. 칸이 좁으면 두세 줄로 나눠 찍는다.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.isTop});

  final int count;
  final bool isTop;

  @override
  Widget build(BuildContext context) {
    final color = count == 0
        ? DalmProfileColors.chartEmpty
        : isTop
        ? DalmColors.textPrimary
        : DalmProfileColors.chartRest;
    final size = count == 0 ? 3.0 : 9.0;
    return Center(
      heightFactor: 1,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 3,
        runSpacing: 3,
        children: [
          for (var i = 0; i < (count == 0 ? 1 : count); i++)
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: SizedBox.square(dimension: size),
            ),
        ],
      ),
    );
  }
}
