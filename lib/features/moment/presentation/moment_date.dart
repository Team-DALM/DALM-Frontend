/// 서버의 등록일 및 월별 필터 기준은 한국 시간이다.
DateTime momentDate(DateTime date) =>
    date.toUtc().add(const Duration(hours: 9));

String momentMonthKey(DateTime date) {
  final local = momentDate(date);
  return '${local.year}-${local.month.toString().padLeft(2, '0')}';
}

String momentMonthLabel(String key) =>
    '${key.substring(0, 4)}년 ${int.parse(key.substring(5))}월';
