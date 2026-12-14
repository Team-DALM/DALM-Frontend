/// 화면에 쓰는 날짜 표기를 한곳에 모은다.
library;

/// `12월 3일`
String dalmMonthDay(DateTime date) {
  final local = date.toLocal();
  return '${local.month}월 ${local.day}일';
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
  if (days <= 0) return '오늘';
  if (days == 1) return '어제';
  return '$days일 전';
}
