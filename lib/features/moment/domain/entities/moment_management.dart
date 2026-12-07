final class SearchNotificationSettings {
  const SearchNotificationSettings({
    this.validationEnabled = true,
    this.matchEnabled = true,
    this.postcardEnabled = true,
    this.searchExpiredEnabled = true,
    this.systemEnabled = true,
  });
  final bool validationEnabled;
  final bool matchEnabled;
  final bool postcardEnabled;
  final bool searchExpiredEnabled;
  final bool systemEnabled;
  bool get enabled => matchEnabled && searchExpiredEnabled;
  bool get isMixed => matchEnabled != searchExpiredEnabled;

  bool valueOf(NotificationSetting setting) => switch (setting) {
    NotificationSetting.dailyRecord => validationEnabled,
    NotificationSetting.match => matchEnabled,
    NotificationSetting.postcard => postcardEnabled,
    NotificationSetting.searchExpired => searchExpiredEnabled,
  };

  SearchNotificationSettings copyWith({
    bool? validationEnabled,
    bool? matchEnabled,
    bool? postcardEnabled,
    bool? searchExpiredEnabled,
    bool? systemEnabled,
  }) {
    return SearchNotificationSettings(
      validationEnabled: validationEnabled ?? this.validationEnabled,
      matchEnabled: matchEnabled ?? this.matchEnabled,
      postcardEnabled: postcardEnabled ?? this.postcardEnabled,
      searchExpiredEnabled: searchExpiredEnabled ?? this.searchExpiredEnabled,
      systemEnabled: systemEnabled ?? this.systemEnabled,
    );
  }
}

enum NotificationSetting { dailyRecord, match, postcard, searchExpired }

final class MomentDeletionResult {
  const MomentDeletionResult({
    required this.wasTodayPhoto,
    this.canRegisterToday,
  });
  final bool wasTodayPhoto;

  /// 삭제 성공 뒤 등록 가능 여부 조회가 실패하면 null.
  final bool? canRegisterToday;
}
