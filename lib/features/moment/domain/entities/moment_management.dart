final class SearchNotificationSettings {
  const SearchNotificationSettings({
    required this.matchEnabled,
    required this.searchExpiredEnabled,
  });
  final bool matchEnabled;
  final bool searchExpiredEnabled;
  bool get enabled => matchEnabled && searchExpiredEnabled;
  bool get isMixed => matchEnabled != searchExpiredEnabled;
}

final class MomentDeletionResult {
  const MomentDeletionResult({
    required this.wasTodayPhoto,
    this.canRegisterToday,
  });
  final bool wasTodayPhoto;

  /// 삭제 성공 뒤 등록 가능 여부 조회가 실패하면 null.
  final bool? canRegisterToday;
}
