import '../../../l10n/l10n.dart';

/// 서버의 등록일 및 월별 필터 기준은 한국 시간이다.
DateTime momentDate(DateTime date) =>
    date.toUtc().add(const Duration(hours: 9));

String momentMonthKey(DateTime date) {
  final local = momentDate(date);
  return '${local.year}-${local.month.toString().padLeft(2, '0')}';
}

/// `2026-08` 꼴의 월 키를 화면 언어의 `2026년 8월` 표기로 바꾼다.
String momentMonthLabel(AppLocalizations l10n, String key) =>
    l10n.dateYearMonth(
      int.parse(key.substring(0, 4)),
      '${int.parse(key.substring(5))}',
    );
