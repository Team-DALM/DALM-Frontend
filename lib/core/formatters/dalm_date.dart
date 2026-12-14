/// 화면에 쓰는 날짜 표기를 한곳에 모은다. 표기는 화면 언어를 따른다.
library;

import 'package:dalm/l10n/l10n.dart';

/// `12월 3일` · `Dec 3` · `12月3日`
String dalmMonthDay(DateTime date) {
  final local = date.toLocal();
  return DalmL10n.current.dateMonthDay('${local.month}', local.day);
}

/// `2026년 12월` · `December 2026` · `2026年12月`
String dalmYearMonth(DateTime date) {
  final local = date.toLocal();
  return DalmL10n.current.dateYearMonth(local.year, '${local.month}');
}

/// `2026년 12월 3일` · `Dec 3, 2026` · `2026年12月3日`
String dalmYearMonthDay(DateTime date) {
  final local = date.toLocal();
  return DalmL10n.current.dateYearMonthDay(
    local.year,
    '${local.month}',
    local.day,
  );
}

/// `오늘`, `어제`, `3일 전`
String dalmDaysAgo(DateTime date, {DateTime? now}) {
  final today = (now ?? DateTime.now()).toLocal();
  final local = date.toLocal();
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  final l10n = DalmL10n.current;
  if (days <= 0) return l10n.commonToday;
  if (days == 1) return l10n.dateYesterday;
  return l10n.dateDaysAgo(days);
}
