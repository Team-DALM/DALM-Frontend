// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get authLoginAccountRestricted => '현재 이용이 제한된 계정이에요.';

  @override
  String get authLoginAccountWithdrawn => '탈퇴 처리된 계정이에요.';

  @override
  String get authLoginAgreeAndLogin => '동의하고 로그인';

  @override
  String get authLoginAppleAuthFailed => 'Apple 인증에 실패했어요. 다시 시도해주세요.';

  @override
  String get authLoginAppleButton => 'Apple로 로그인';

  @override
  String get authLoginAppleFailed => 'Apple 로그인에 실패했어요. 다시 시도해주세요.';

  @override
  String get authLoginAppleTemporarilyUnavailable =>
      'Apple 로그인 연결이 원활하지 않아요. 잠시 후 다시 시도해주세요.';

  @override
  String get authLoginAppleUnavailable => '현재 Apple 로그인을 이용할 수 없어요.';

  @override
  String get authLoginConsentAge => '[필수] 만 14세 이상이에요';

  @override
  String get authLoginConsentGemini =>
      '[필수] 사진을 Google Gemini로 보내 AI 제목과 매칭 설명을 만드는 데 동의해요';

  @override
  String get authLoginConsentGeminiReference => '개인정보 처리방침 6~8장';

  @override
  String get authLoginConsentPrivacy => '[필수] 개인정보 처리방침에 따른 개인정보 수집·이용에 동의해요';

  @override
  String authLoginConsentSentence(String terms, String privacy) {
    return '로그인 전에 DALM의 $terms 및\n$privacy를 확인해 주세요.';
  }

  @override
  String get authLoginConsentSheetMessage => '로그인 전에 이용약관과 개인정보 처리방침을 확인해 주세요.';

  @override
  String get authLoginConsentSheetTitle => '서비스 이용 동의';

  @override
  String get authLoginConsentTerms => '[필수] 서비스 이용약관에 동의해요';

  @override
  String get authLoginFailed => '로그인에 실패했습니다.';

  @override
  String get authLoginHeadline => '당신의 하루가\n나란해질 준비를 해요.';

  @override
  String get authLoginInvalidResponse => '로그인 응답 형식이 올바르지 않습니다.';

  @override
  String get authLoginKakaoButton => '카카오 로그인';

  @override
  String get authLoginKakaoFailed => '카카오 로그인에 실패했어요. 다시 시도해주세요.';

  @override
  String get authLoginLinkOpenFailed => '페이지를 열지 못했습니다.';

  @override
  String authLoginOpenLink(String label) {
    return '$label 열기';
  }

  @override
  String get authLoginPhotoLabelWithinSevenDays => '7일 안에';

  @override
  String get authLoginTermsOfService => '서비스 이용약관';

  @override
  String get authSessionExpired => '로그인이 만료됐어요. 다시 로그인해 주세요.';

  @override
  String get commonBack => '뒤로 가기';

  @override
  String get commonBackToMoments => '순간들로 돌아가기';

  @override
  String get commonCancel => '취소';

  @override
  String get commonChooseAnotherPhoto => '다른 사진 선택하기';

  @override
  String get commonClose => '닫기';

  @override
  String get commonComposition => '구도';

  @override
  String get commonConfirm => '확인';

  @override
  String commonDaysLeft(int days) {
    return '$days일 남음';
  }

  @override
  String get commonEmptyServerResponse => '서버 응답이 비어 있습니다.';

  @override
  String get commonFoundMoment => '닮은 순간을 발견했어요.';

  @override
  String get commonInvalidServerData => '서버 응답의 data 형식이 올바르지 않습니다.';

  @override
  String get commonMore => '더보기';

  @override
  String get commonMyScene => '나의 장면';

  @override
  String get commonPhotoCheckFailed => '사진을 확인하지 못했어요';

  @override
  String get commonPhotoLoadFailed => '사진을 불러오지 못했습니다';

  @override
  String get commonPrivacyPolicy => '개인정보 처리방침';

  @override
  String get commonReceivedPostcard => '받은 엽서';

  @override
  String get commonRefreshFailed => '새로 불러오지 못했어요.';

  @override
  String get commonReportAlsoBlocks => '신고가 접수되면 상대도 함께 차단돼요.';

  @override
  String get commonRetry => '다시 시도';

  @override
  String get commonSearching => '탐색 중';

  @override
  String get commonSearchingForMoment => '닮은 순간을 찾고 있어요.';

  @override
  String get commonSeeAll => '모두 보기';

  @override
  String get commonSelected => '선택됨';

  @override
  String get commonSentPostcard => '보낸 엽서';

  @override
  String get commonStrangerScene => '낯선 이의 장면';

  @override
  String get commonToday => '오늘';

  @override
  String get commonTodaysPhoto => '오늘의 사진';

  @override
  String get commonTodaysRecord => '오늘의 기록';

  @override
  String get commonWritePostcard => '엽서 쓰기';

  @override
  String get coreAppBarNotifications => '알림';

  @override
  String get coreAuthAccessTokenReadFailed => 'Access Token을 읽지 못했습니다.';

  @override
  String get coreAuthRefreshTokenMissing => '저장된 Refresh Token이 없습니다.';

  @override
  String get coreAuthTokenRefreshEmptyResponse => '토큰 재발급 응답이 비어 있습니다.';

  @override
  String get coreAuthTokenRefreshFailed => '토큰 재발급에 실패했습니다.';

  @override
  String get coreAuthTokenRefreshInvalidData =>
      '토큰 재발급 응답의 data 형식이 올바르지 않습니다.';

  @override
  String get coreBootstrapFailed => '앱 환경을 준비하지 못했어요.';

  @override
  String get coreLoading => '로딩 중';

  @override
  String get coreLoadingContent => '불러오는 중';

  @override
  String get coreNavMe => '나';

  @override
  String get coreNavMoments => '순간들';

  @override
  String get coreNavPostcards => '엽서함';

  @override
  String get coreNetworkBadCertificate => '서버의 보안 인증서를 확인할 수 없습니다.';

  @override
  String get coreNetworkCancelled => '요청이 취소되었습니다.';

  @override
  String get coreNetworkConnectionError => '네트워크 연결을 확인해주세요.';

  @override
  String get coreNetworkConnectionTimeout => '서버 연결 시간이 초과되었습니다.';

  @override
  String get coreNetworkReceiveTimeout => '서버 응답 시간이 초과되었습니다.';

  @override
  String get coreNetworkRequestFailed => '서버 요청에 실패했습니다.';

  @override
  String get coreNetworkSendTimeout => '요청 전송 시간이 초과되었습니다.';

  @override
  String get coreNetworkTransformTimeout => '응답 데이터 처리 시간이 초과되었습니다.';

  @override
  String get coreNetworkUnknownError => '알 수 없는 오류가 발생했습니다.';

  @override
  String get corePhotoLoading => '사진 로딩 중';

  @override
  String get corePhotoPairHiddenLabel => '아직 가려진\n낯선 사람의 장면';

  @override
  String coreProgressDayLabel(int day) {
    return '$day일째';
  }

  @override
  String coreProgressDayLabelEnded(int day) {
    return '$day일째 · 종료';
  }

  @override
  String dateDaysAgo(int days) {
    return '$days일 전';
  }

  @override
  String dateMonthDay(String month, int day) {
    return '$month월 $day일';
  }

  @override
  String dateYearMonth(int year, String month) {
    return '$year년 $month월';
  }

  @override
  String dateYearMonthDay(int year, String month, int day) {
    return '$year년 $month월 $day일';
  }

  @override
  String get dateYesterday => '어제';

  @override
  String get homeAccordionHintDetail => '상세 보기';

  @override
  String get homeAccordionHintEnlarge => '크게 보기';

  @override
  String get homeAccordionHintExpand => '펼치기';

  @override
  String get homeDataLoadFailed => '홈 데이터를 불러오지 못했습니다.';

  @override
  String get homeEmptySearchingBody => '사진을 남기면 닮은 장면을 7일 동안 찾아요.';

  @override
  String get homeEmptySearchingTitle => '아직 찾고 있는 닮은 순간이 없어요.';

  @override
  String get homeLoadFailed => '홈 데이터를 불러오지 못했어요.';

  @override
  String homeMomentStamp(String date, int day) {
    return '$date  ·  $day일째';
  }

  @override
  String get homeNotificationsTooltip => '알림';

  @override
  String get homeNotificationsUnreadTooltip => '읽지 않은 알림';

  @override
  String get homeOpenSimilarMoment => '닮은 순간 열기';

  @override
  String homeRecentMatchFoundStamp(String when) {
    return '$when · 닮은 순간 발견';
  }

  @override
  String homeRecentMatchNewCount(int count) {
    return '$count개의 새로운 발견';
  }

  @override
  String get homeRecentMatchSectionLabel => '최근 매칭';

  @override
  String homeRecentMatchSemantics(String title) {
    return '$title, 닮은 순간 열기';
  }

  @override
  String homeSearchingCardDaySemantics(int day) {
    return '탐색 $day일 차';
  }

  @override
  String get homeSearchingMomentsTitle => '탐색 중인 순간';

  @override
  String homeSearchingSectionCount(int count) {
    return '$count개';
  }

  @override
  String get homeSearchingSectionTitle => '평행한 순간을 찾는 중';

  @override
  String get homeSectionLoadFailed => '불러오지 못했어요.';

  @override
  String get homeTodayAnalyzing => '사진 분석 중';

  @override
  String get homeTodayCannotRegister => '지금은 사진을 등록할 수 없어요.';

  @override
  String get homeTodayChooseAnother => '다른 사진을 선택해 주세요.';

  @override
  String get homeTodayLoadFailed => '오늘의 사진을 불러오지 못했어요.';

  @override
  String get homeTodayMatchedTitle => '닮은 순간을 발견했어요';

  @override
  String get homeTodayPrompt => '오늘은 어떤 장면을\n남기고 싶나요?';

  @override
  String get homeTodayRejectedTitle => '이 장면은 남기기 어려워요';

  @override
  String get homeTodayRetryLater => '잠시 후 다시 등록해 주세요.';

  @override
  String get homeTodayReupload => '사진 다시 등록하기';

  @override
  String get homeTodaySearchingTitle => '오늘의 장면을 남겼어요';

  @override
  String homeTodayStamp(String date) {
    return '오늘  ·  $date';
  }

  @override
  String get homeTodayUpload => '오늘 사진 올리기';

  @override
  String get homeTodayUploadFailedTitle => '사진을 보내지 못했어요';

  @override
  String get homeTodayUploadRetrying => '연결이 불안정해 다시 보내는 중';

  @override
  String homeTodayUploading(int percent) {
    return '올리는 중 $percent%';
  }

  @override
  String get homeTodayUploadingTitle => '오늘의 장면을 올리고 있어요';

  @override
  String get homeTodayValidatingTitle => '오늘의 장면을 살펴보고 있어요';

  @override
  String get homeTodayWhySimilar => '두 사진이 닮은 이유';

  @override
  String get matchDetailExplanationUnavailable => '매칭 이유를 아직 확인할 수 없어요.';

  @override
  String matchDetailFoundOn(String date) {
    return '발견 · $date';
  }

  @override
  String get matchDetailHeadline => '서로 다른 곳에서,\n비슷한 순간을 보았어요';

  @override
  String get matchDetailInvalidData => '매칭 상세 응답의 data 형식이 올바르지 않습니다.';

  @override
  String get matchDetailLoadFailed => '닮은 순간을 불러오지 못했어요.';

  @override
  String get matchDetailRatePrompt => '두 장면이 닮아 보이나요?';

  @override
  String get matchDetailSheetTitle => '이 닮은 순간';

  @override
  String get matchDetailTitle => '닮은 순간';

  @override
  String get matchDetailUnavailable => '매칭 상세 정보를 아직 확인할 수 없어요.';

  @override
  String get matchEvaluationAnonymousUser => '익명 사용자';

  @override
  String get matchEvaluationHideFailed => '이 순간을 숨기지 못했어요. 다시 시도해주세요.';

  @override
  String get matchEvaluationLoadFailed => '매칭 정보를 불러오지 못했어요.';

  @override
  String get matchEvaluationOptionNotSimilarDescription =>
      '다음에는 이런 결과를 피하고 싶어요.';

  @override
  String get matchEvaluationOptionNotSimilarTitle => '전혀 닮지 않았어요';

  @override
  String get matchEvaluationOptionSomewhatSimilarDescription =>
      '일부 특징은 비슷하게 느껴져요.';

  @override
  String get matchEvaluationOptionSomewhatSimilarTitle => '조금 닮았어요';

  @override
  String get matchEvaluationOptionUnsureDescription => '닮은 점을 판단하기 어려워요.';

  @override
  String get matchEvaluationOptionUnsureTitle => '잘 모르겠어요';

  @override
  String get matchEvaluationOptionVerySimilarDescription =>
      '빛·구도·분위기가 모두 닮았어요.';

  @override
  String get matchEvaluationOptionVerySimilarTitle => '정말 닮았어요';

  @override
  String get matchEvaluationPrivateNotice => '상대방에게는 평가 내용이 공개되지 않아요.';

  @override
  String get matchEvaluationPurpose => '평가는 다음 매칭을 더 잘 찾는 데 사용돼요.';

  @override
  String get matchEvaluationQuestion => '두 장면이 얼마나 닮았나요?';

  @override
  String get matchEvaluationSaveFailed => '평가를 저장하지 못했어요. 다시 시도해주세요.';

  @override
  String get matchEvaluationSaved => '평가를 보냈어요.';

  @override
  String get matchEvaluationSubmit => '평가 보내기';

  @override
  String get matchEvaluationSubmitting => '평가 보내는 중...';

  @override
  String get matchEvaluationTitle => '매칭 평가';

  @override
  String get matchManagementBlock => '익명 사용자 차단';

  @override
  String get matchManagementBlockDescription => '서로의 사진이 다시 매칭되지 않아요.';

  @override
  String get matchManagementHide => '이 순간 숨기기';

  @override
  String get matchManagementHideDescription => '목록에서 숨기며 언제든 다시 표시할 수 있어요.';

  @override
  String get matchManagementRate => '닮은 정도 평가하기';

  @override
  String get matchManagementReportPhoto => '사진 신고하기';

  @override
  String get matchManagementReportPhotoDescription => '문제되는 사진과 신고 사유를 확인해요.';

  @override
  String get matchNotFound => '매칭을 찾지 못했어요.';

  @override
  String get matchPhotoInfoInvalid => '매칭 사진 정보가 올바르지 않습니다.';

  @override
  String get matchPostcardBlocked => '지금은 엽서를 보낼 수 없어요';

  @override
  String get matchPostcardWaitingFirstDescription =>
      '사진을 먼저 남긴 상대가 엽서를 건넬 차례예요.';

  @override
  String get matchPostcardWaitingFirstTitle => '상대의 첫 엽서를 기다리고 있어요';

  @override
  String get matchPostcardWaitingReplyDescription =>
      '엽서를 건넸어요. 다음 엽서는 상대가 보낼 차례예요.';

  @override
  String get matchPostcardWaitingReplyTitle => '상대의 답장을 기다리고 있어요';

  @override
  String get matchPostcardYourTurn => '엽서 한 장을 건넬 차례예요.';

  @override
  String get matchReportUser => '사용자 신고';

  @override
  String get matchRevealHeadline => '하루에 닮은 순간을 찾았어요.';

  @override
  String get matchRevealOpen => '두 장면이 닮은 이유 보기';

  @override
  String get matchSimilarityColor => '색감';

  @override
  String get matchSimilarityMood => '분위기';

  @override
  String get matchSimilarityObjects => '사물';

  @override
  String get matchSimilarityScene => '장면';

  @override
  String matchSimilaritySemanticsItem(String label, String value) {
    return '$label $value';
  }

  @override
  String matchSimilaritySemanticsLabel(String summary) {
    return '닮은 정도: $summary';
  }

  @override
  String matchUnsupportedPostcardPermission(String value) {
    return '지원하지 않는 엽서 발송 상태입니다: $value';
  }

  @override
  String momentDateWithDay(String date, int day) {
    return '$date · $day일째';
  }

  @override
  String get momentDeleteDialogConfirm => '탐색 중단하고 삭제';

  @override
  String get momentDeleteDialogIrreversible => '삭제한 사진은 앱에서 되돌릴 수 없어요.';

  @override
  String get momentDeleteDialogKeep => '계속 탐색하기';

  @override
  String get momentDeleteDialogMessage => '삭제한 사진으로는 더 이상 닮은 장면을 찾지 않아요.';

  @override
  String get momentDeleteDialogNoteNoMatch => '이 장면으로 더 이상 매칭하지 않아요';

  @override
  String get momentDeleteDialogNoteRemoved => '사진이 나의 순간들에서 삭제돼요';

  @override
  String get momentDeleteDialogNoteSearchStops => '이 사진의 탐색을 중단해요';

  @override
  String get momentDeleteDialogTitle => '이 장면의 탐색을\n중단할까요?';

  @override
  String get momentDeleteFailed => '삭제하지 못했어요. 다시 시도해주세요.';

  @override
  String get momentDeletePhotoSemantics => '삭제할 사진';

  @override
  String get momentDeletedBody => '사진을 지우고, 이 사진으로\n닮은 장면을 찾던 탐색도 멈췄어요.';

  @override
  String get momentDeletedHeadline => '이 장면을 놓아주었어요.';

  @override
  String get momentDeletedManageTitle => '순간 관리';

  @override
  String get momentDeletedNextRecordAvailable => '오늘 등록 가능';

  @override
  String get momentDeletedNextRecordCheckToday => '오늘 화면에서 확인';

  @override
  String get momentDeletedNextRecordLabel => '다음 기록';

  @override
  String get momentDeletedNextRecordUnavailable => '오늘 등록 불가';

  @override
  String get momentDeletedSearchLabel => '닮은 장면 탐색';

  @override
  String get momentDeletedSelectedPhoto => '선택한 사진';

  @override
  String get momentDeletedStatusDeleted => '삭제됨';

  @override
  String get momentDeletedStatusStopped => '중단됨';

  @override
  String momentDetailDateTime(String month, int day, String time) {
    return '$month월 $day일 $time';
  }

  @override
  String get momentDetailExpiredArchivedNote => '순간들의 지나간 순간에 보관됐어요.';

  @override
  String get momentDetailExpiredHeadline => '이번에는 평행한 순간을\n만나지 못했어요.';

  @override
  String get momentDetailExpiredProgressSemantics => '7일 탐색 종료, 매칭되지 않음';

  @override
  String get momentDetailExpiredStillYours => '그래도 이 장면은 당신의 하루로 남아 있어요.';

  @override
  String get momentDetailLoadFailed => '순간을 불러오지 못했어요.';

  @override
  String get momentDetailMatchedBody => '당신이 남긴 사진이 닮은 장면과 이어졌어요.';

  @override
  String momentDetailMetaFound(String dateTime) {
    return '$dateTime · 발견';
  }

  @override
  String momentDetailMetaPast(String dateTime) {
    return '$dateTime · 지나간 순간 · 7일 탐색';
  }

  @override
  String momentDetailMetaSearching(String dateTime, int day) {
    return '$dateTime · 탐색 중 $day일째';
  }

  @override
  String get momentDetailNotFound => '이 순간을 찾을 수 없어요.';

  @override
  String get momentDetailPhotoSemantics => '내가 남긴 사진';

  @override
  String get momentDetailPrivacyNote => '사진의 촬영 정보는 상대에게 공개되지 않아요.';

  @override
  String momentDetailProgressSemantics(int day) {
    return '7일 탐색 중 $day일 차';
  }

  @override
  String get momentDetailRowPeriod => '탐색 기간';

  @override
  String get momentDetailRowPeriodMatched => '매칭 완료';

  @override
  String get momentDetailRowPeriodRecent => '최근 7일';

  @override
  String get momentDetailRowResult => '탐색 결과';

  @override
  String get momentDetailRowResultUnmatched => '매칭되지 않음';

  @override
  String get momentDetailRowStatus => '탐색 상태';

  @override
  String get momentDetailRowStatusComparing => '구도 · 빛 · 분위기 비교 중';

  @override
  String get momentDetailRowStatusFound => '닮은 장면 발견';

  @override
  String get momentDetailSearchingHeadline => '당신이 남긴 순간과\n닮은 장면을 찾고 있어요.';

  @override
  String momentDetailSearchingHeadlineTitledEul(String title) {
    return '$title을\n닮은 장면을 찾고 있어요.';
  }

  @override
  String momentDetailSearchingHeadlineTitledReul(String title) {
    return '$title를\n닮은 장면을 찾고 있어요.';
  }

  @override
  String get momentDetailTitle => '나의 순간';

  @override
  String momentExpiredCardDateLabel(String date) {
    return '$date · 7일 탐색';
  }

  @override
  String get momentExpiredCardEnded => '7일 탐색이 종료됐어요.';

  @override
  String get momentExpiredCardFallbackTitle => '지나간 순간';

  @override
  String momentExpiredCardSemantics(String title) {
    return '$title, 7일 탐색 종료, 장면 다시 보기';
  }

  @override
  String get momentExpiredCardViewAgain => '장면 다시 보기';

  @override
  String get momentExpiredListEmptyBody => '탐색이 끝난 사진은\n여기에 소중히 남겨둘게요.';

  @override
  String get momentExpiredListLoadFailed => '지나간 순간을 불러오지 못했어요.';

  @override
  String get momentGalleryMatchedFallbackTitle => '닮은 순간';

  @override
  String get momentGalleryPostcardNew => '새 엽서';

  @override
  String get momentGalleryPostcardWaiting => '기다리는 중';

  @override
  String get momentGalleryRecordedFallbackTitle => '기록한 장면';

  @override
  String momentGallerySemantics(String date, String title) {
    return '$date, $title';
  }

  @override
  String momentGallerySemanticsPostcard(
    String date,
    String title,
    String postcard,
  ) {
    return '$date, $title, $postcard';
  }

  @override
  String momentGallerySemanticsSearching(String date, String title, int days) {
    return '$date, $title, $days일 남음';
  }

  @override
  String get momentKeptFallbackTitle => '기억에 남겨둔 순간';

  @override
  String get momentListInvalidData => '순간 목록 응답의 data 형식이 올바르지 않습니다.';

  @override
  String get momentListInvalidNextPage => '순간 목록의 다음 페이지 정보가 올바르지 않습니다.';

  @override
  String get momentListLoadFailed => '순간 목록을 불러오지 못했습니다.';

  @override
  String get momentLoadMore => '더 보기';

  @override
  String get momentLoadMoreFailed => '다음 순간들을 불러오지 못했어요.';

  @override
  String get momentLoadingMore => '불러오는 중…';

  @override
  String get momentManageDeleteDescription => '사진을 삭제하고 이 장면의 탐색을 중단해요.';

  @override
  String get momentManageDeleteNote => '매칭된 이후에는 이 메뉴에서 사진을 삭제할 수 없어요.';

  @override
  String get momentManageDeleteTitle => '탐색 중단 및 사진 삭제';

  @override
  String get momentManageNotificationDescription =>
      '모든 순간의 매칭·7일 탐색 종료 알림에 적용돼요.';

  @override
  String get momentManageNotificationLoadFailed => '알림 설정을 불러오지 못했어요.';

  @override
  String get momentManageNotificationLoading => '알림 설정을 불러오는 중';

  @override
  String get momentManageNotificationMixed => '현재 두 알림 설정이 달라요. 켜면 둘 다 받아요.';

  @override
  String get momentManageNotificationSaveFailed =>
      '알림 설정을 저장하지 못했어요. 다시 시도해주세요.';

  @override
  String get momentManageNotificationTitle => '탐색 결과 알림';

  @override
  String get momentManageSheetTitle => '탐색 중인 사진 관리';

  @override
  String get momentManagementInvalidData => '사진 관리 응답의 data 형식이 올바르지 않습니다.';

  @override
  String get momentManagementRequestFailed => '사진 관리 요청을 처리하지 못했습니다.';

  @override
  String momentMatchedCardDateLabel(String date, String ago) {
    return '$date · $ago';
  }

  @override
  String get momentMatchedCardPostcardBlocked => '지금은 엽서를 보낼 수 없어요';

  @override
  String get momentMatchedCardPostcardNotSent => '엽서 한 장을 건네보세요';

  @override
  String get momentMatchedCardPostcardReceived => '새 엽서가 도착했어요';

  @override
  String get momentMatchedCardPostcardReceivedRead => '받은 엽서를 보관했어요';

  @override
  String get momentMatchedCardPostcardSent => '내가 엽서를 보냈어요';

  @override
  String get momentMatchedCardPostcardUnknown => '엽서를 확인해 보세요';

  @override
  String get momentMatchedCardPostcardWaiting => '상대의 엽서를 기다리는 중';

  @override
  String get momentMatchedCardView => '평행한 순간 보기';

  @override
  String get momentMatchedDataMissing => '매칭 완료 순간의 매칭 정보가 부족합니다.';

  @override
  String get momentMatchedListEmptyBody => '닮은 순간을 찾으면\n여기에 모아 보여드릴게요.';

  @override
  String get momentMatchedListEmptyTitle => '발견한 순간이 없어요.';

  @override
  String get momentMatchedListHint => '두 장면을 누르면 매칭 상세와 엽서를 확인할 수 있어요.';

  @override
  String get momentMatchedListLoadFailed => '발견한 순간을 불러오지 못했어요.';

  @override
  String get momentMonthAll => '전체 기간';

  @override
  String momentMonthName(String month) {
    return '$month월';
  }

  @override
  String get momentMonthNextYear => '다음 연도';

  @override
  String get momentMonthPreviousYear => '이전 연도';

  @override
  String get momentMonthSheetTitle => '기간 선택';

  @override
  String momentMonthYear(int year) {
    return '$year년';
  }

  @override
  String get momentMonthlySummaryInvalidData => '월별 시선 요약 응답 형식이 올바르지 않습니다.';

  @override
  String get momentMonthlySummaryLoadFailed => '월별 시선 요약을 불러오지 못했습니다.';

  @override
  String get momentPageTitle => '순간들';

  @override
  String get momentSearchingCardFallbackTitle => '탐색 중인 사진';

  @override
  String momentSearchingCardSemantics(String title, int day, int days) {
    return '$title, $day일 차, $days일 남음';
  }

  @override
  String get momentSearchingDataMissing => '탐색 중인 순간의 탐색 진행 정보가 부족합니다.';

  @override
  String get momentSearchingListEmptyBody => '오늘의 사진을 남기면\n닮은 순간을 찾아볼게요.';

  @override
  String get momentSearchingListLoadFailed => '탐색 중인 순간을 불러오지 못했어요.';

  @override
  String get momentSectionFound => '발견';

  @override
  String momentSectionFoundCount(int count) {
    return '발견 $count';
  }

  @override
  String get momentSectionFoundEmpty => '아직 발견한 순간이 없어요.';

  @override
  String get momentSectionPast => '지나간 순간';

  @override
  String momentSectionPastCount(int count) {
    return '지나간 순간 $count';
  }

  @override
  String get momentSectionPastEmpty => '지나간 순간이 없어요.';

  @override
  String momentSectionSearchingCount(int count) {
    return '탐색 중 $count';
  }

  @override
  String get momentSectionSearchingEmpty => '탐색 중인 순간이 없어요.';

  @override
  String get momentUnmatchedStillYours => '연결되지 않은 사진도 당신의 하루로 계속 남아 있어요.';

  @override
  String momentUnsupportedStatus(String status) {
    return '지원하지 않는 순간 상태입니다: $status';
  }

  @override
  String get notificationDataListLoadFailed => '알림 목록을 불러오지 못했습니다.';

  @override
  String get notificationDataMarkReadFailed => '알림을 읽음 처리하지 못했습니다.';

  @override
  String get notificationDelete => '삭제';

  @override
  String get notificationDeleteAction => '알림 삭제';

  @override
  String get notificationDeleteFailed => '알림을 삭제하지 못했어요. 다시 시도해주세요.';

  @override
  String get notificationEmpty => '아직 도착한 알림이 없어요.';

  @override
  String get notificationEmptyUnread => '새 알림을 모두 확인했어요.';

  @override
  String get notificationFilterAll => '전체';

  @override
  String get notificationFilterUnread => '안 읽음';

  @override
  String get notificationLoadFailed => '알림을 불러오지 못했어요.';

  @override
  String get notificationLoadMoreFailed => '알림을 더 불러오지 못했어요.';

  @override
  String get notificationMarkAllRead => '모두 읽음';

  @override
  String get notificationMarkAllReadFailed => '모든 알림을 읽음 처리하지 못했어요.';

  @override
  String get notificationMarkReadFailed => '알림을 읽음 처리하지 못했어요.';

  @override
  String get notificationShowAll => '전체 알림 보기';

  @override
  String notificationTimeDateAt(String date, String time) {
    return '$date $time';
  }

  @override
  String notificationTimeHoursAgo(int hours) {
    return '$hours시간 전';
  }

  @override
  String get notificationTimeJustNow => '방금 전';

  @override
  String notificationTimeMinutesAgo(int minutes) {
    return '$minutes분 전';
  }

  @override
  String notificationTimeYesterdayAt(String time) {
    return '어제 $time';
  }

  @override
  String get notificationTitle => '알림';

  @override
  String get notificationUnreadLabel => '읽지 않음';

  @override
  String get onboardingFirstDescription =>
      '잘 찍은 사진보다 오늘 마음에 남은 장면을\n부담 없이 한 장 기록해보세요.';

  @override
  String get onboardingFirstTitle => '하루에서, 한 장만 남겨요.';

  @override
  String get onboardingNext => '다음';

  @override
  String get onboardingSecondDescription =>
      '다른 누군가가 기록한 장면 중\n구도와 빛, 분위기가 닮은 한 장을 연결해요.';

  @override
  String get onboardingSecondTitle => '7일 동안, 닮은 시선을 찾아요.';

  @override
  String get onboardingSecondWithinSevenDays => '7일 안에';

  @override
  String get onboardingSplashCaption => '서로 다른 하루가\n잠시 서로를 닮았어요.';

  @override
  String get onboardingSplashCheckFailed =>
      '로그인 상태를 확인하지 못했어요.\n연결을 확인하고 다시 시도해 주세요.';

  @override
  String get onboardingSplashTagline => '사진 한 장에서 시작되는 우연';

  @override
  String get onboardingStart => 'DALM 시작하기';

  @override
  String get onboardingThirdDescription =>
      '실시간 채팅 대신 단 한 번의 마음을\n익명의 엽서로 조용히 건넬 수 있어요.';

  @override
  String get onboardingThirdPostcardSample =>
      '오늘 당신의 장면 너머에\n제 하루도 조금 다르게 보였어요.';

  @override
  String get onboardingThirdTitle => '닮은 순간에, 엽서 한 장.';

  @override
  String get photoAnalysisContinuesNote => '앱을 닫아도 등록한 사진의 분석은 계속돼요.';

  @override
  String get photoAnalysisErrorEmptyResponse => '사진 상태 응답이 비어 있습니다.';

  @override
  String get photoAnalysisErrorInvalidData => '사진 상태 응답의 data 형식이 올바르지 않습니다.';

  @override
  String get photoAnalysisErrorNotReady => '사진 분석 결과가 아직 준비되지 않았습니다.';

  @override
  String get photoAnalysisErrorStatusCheckFailed => '사진 상태를 확인하지 못했습니다.';

  @override
  String get photoAnalysisErrorUnsupportedStatus => '지원하지 않는 사진 분석 상태입니다.';

  @override
  String get photoAnalysisHeadline => '사진 속 빛과 구도를 읽고 있어요.';

  @override
  String get photoAnalysisImageSemantics => '분석 중인 오늘의 장면';

  @override
  String get photoAnalysisSlowNotice => '평소보다 조금 더 걸리고 있어요. 홈에서 기다려도 괜찮아요.';

  @override
  String get photoAnalysisStatusFailedBody =>
      '사진은 이미 접수됐어요.\n다시 업로드할 필요 없이\n상태만 확인해 주세요.';

  @override
  String get photoAnalysisStatusFailedHeadline => '사진 상태를 확인하지 못했어요.';

  @override
  String get photoAnalysisStatusRecheck => '다시 확인하기';

  @override
  String get photoAnalysisStatusTitle => '사진 상태 확인';

  @override
  String get photoAnalysisStatusWaitingBody => '오늘 화면에서 나중에\n분석 결과를 확인할 수 있어요.';

  @override
  String get photoAnalysisStatusWaitingHeadline => '사진을 계속 분석하고 있어요.';

  @override
  String get photoAnalysisStepLightAndColor => '빛과 색';

  @override
  String get photoAnalysisStepSafety => '안전 확인';

  @override
  String get photoAnalysisStepScene => '장면 이해';

  @override
  String get photoAnalysisStepUpload => '사진 올리기';

  @override
  String get photoAnalysisSubtitle => '잠시만 기다리면 오늘의 탐색이 시작돼요.';

  @override
  String get photoAnalysisTitle => '장면을 읽는 중';

  @override
  String photoAnalysisUploadPercentSemantics(int percent) {
    return '사진 올리는 중 $percent퍼센트';
  }

  @override
  String photoAnalysisUploadRetrying(int attempt, int total) {
    return '연결이 불안정해 다시 보내고 있어요 ($attempt/$total)';
  }

  @override
  String get photoAnalysisUploadingHeadline => '사진을 올리고 있어요.';

  @override
  String photoAnalysisUploadingSubtitle(int percent) {
    return '올리는 중 $percent% · 다 올리면 바로 장면을 읽기 시작해요.';
  }

  @override
  String get photoAnalysisWaitOnHome => '홈에서 기다리기';

  @override
  String get photoBackToTodayScreen => '오늘 화면으로 돌아가기';

  @override
  String get photoCameraPermissionAllow => '카메라 사용 허용';

  @override
  String get photoCameraPermissionDeny => '지금은 허용하지 않기';

  @override
  String get photoCameraPermissionMessage =>
      '오늘의 사진을 촬영하기 위해 사용하며 허락 없이 카메라를 실행하지 않아요.';

  @override
  String get photoCameraPermissionNote => '설정에서 언제든 변경할 수 있어요.';

  @override
  String get photoCameraPermissionTitle => '카메라 사용 권한이 필요해요';

  @override
  String get photoCameraSettingsMessage =>
      '카메라 권한이 꺼져 있어요. 앱 설정에서 카메라 권한을 켜면 촬영할 수 있어요.';

  @override
  String get photoCameraSettingsOpen => '설정 열기';

  @override
  String get photoCameraSettingsTitle => '설정에서 카메라를 허용해 주세요';

  @override
  String get photoCropExportFailed =>
      '편집한 사진을 기기에 저장하지 못했어요. 저장 공간을 확인한 뒤 다시 시도해 주세요.';

  @override
  String get photoCropFixedRatio => '고정 비율';

  @override
  String get photoCropHint => '손가락으로 확대하고 움직여 장면을 맞춰주세요.';

  @override
  String get photoCropNext => '다음';

  @override
  String get photoCropReset => '초기화';

  @override
  String get photoCropResetTooltip => '사진 위치 초기화';

  @override
  String get photoCropRotate => '회전';

  @override
  String get photoCropRotateTooltip => '사진 90도 회전';

  @override
  String get photoCropTitle => '사진 맞추기';

  @override
  String get photoCropUploading => '사진을 등록하고 있어요.';

  @override
  String get photoCropUploadingSemantics => '사진 등록 진행 중';

  @override
  String get photoRecordHeadline => '오늘의 장면을 남겼어요.';

  @override
  String get photoRecordImageSemantics => '오늘 기록으로 남긴 장면';

  @override
  String get photoRecordSubtitle => '이제 닮은 시선이 도착할 때까지 천천히 기다려요.';

  @override
  String get photoRecordViewMyMoment => '내 순간 자세히 보기';

  @override
  String get photoRejectedBodyDefault =>
      '사진 검증 기준을 충족하지 못했어요.\n다른 사진을 선택해 주세요.';

  @override
  String get photoRejectedBodyValidationFailed =>
      '사진은 전송됐지만 검증을 마치지 못했어요. 잠시 후 오늘 화면에서 같은 사진을 다시 등록해 보세요.';

  @override
  String get photoRejectedDeleteFailed => '사진을 삭제하지 못했어요. 다시 시도해 주세요.';

  @override
  String get photoRejectedHeadline => '장면을 충분히 읽지 못했어요.';

  @override
  String get photoRejectedHeadlineValidationFailed => '사진을 확인하지 못했어요.';

  @override
  String get photoRejectedImageNotUploaded => '이 사진은 업로드되지 않았어요.';

  @override
  String get photoRejectedImageSemantics => '검증을 통과하지 못한 오늘의 장면';

  @override
  String get photoRejectedLeaveForLater => '오늘은 나중에 남기기';

  @override
  String get photoRejectedNotStoredNote => '거절된 사진과 AI 분석 정보는 서버에 저장되지 않아요.';

  @override
  String get photoRejectedRetryLater => '잠시 후 다시 시도하기';

  @override
  String get photoRejectedTitle => '사진을 다시 골라주세요';

  @override
  String get photoRejectedTitleValidationFailed => '사진 검증 오류';

  @override
  String get photoRejectionReasonAdvertisement => '광고성 이미지';

  @override
  String get photoRejectionReasonDuplicatePhoto => '중복 사진';

  @override
  String get photoRejectionReasonQrOrBarcode => 'QR·바코드 포함';

  @override
  String get photoRejectionReasonScreenshot => '화면 캡처 이미지';

  @override
  String get photoRejectionReasonSensitiveInformation => '개인정보 포함';

  @override
  String get photoRejectionReasonSexualOrViolent => '부적절한 콘텐츠';

  @override
  String get photoRejectionReasonTextDominant => '글자 비중이 높음';

  @override
  String get photoRejectionReasonTooBlurry => '낮은 선명도';

  @override
  String get photoRejectionReasonTooDark => '빛 정보 부족';

  @override
  String get photoRejectionReasonValidationFailed => '일시적인 검증 오류';

  @override
  String get photoRejectionReasonsLabel => '확인하기 어려웠던 부분';

  @override
  String photoSearchCompareNote(int days) {
    return '업로드 사진이 $days일 이내의 사진들과 비교돼요.';
  }

  @override
  String photoSearchDayProgress(int day, int total) {
    return '$day일째 / $total일';
  }

  @override
  String photoSearchDaysLater(int days) {
    return '$days일 후';
  }

  @override
  String get photoSearchStartTitle => '평행한 순간 탐색 시작';

  @override
  String photoSearchTimelineSemantics(int total, int day) {
    return '$total일 탐색 중 $day일 차';
  }

  @override
  String get photoUploadAlbumDescription => '최근 사진에서 한 장을 골라요.';

  @override
  String get photoUploadAlbumOpenFailed => '앨범을 열지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadAlbumTitle => '앨범에서 선택하기';

  @override
  String get photoUploadCameraDescription => '지금 마주한 장면을 바로 남겨요.';

  @override
  String get photoUploadCameraOpenFailed => '카메라를 열지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadCameraPermissionCheckFailed =>
      '카메라 권한을 확인하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadCameraPermissionRestricted =>
      '이 기기에서는 카메라 권한을 변경할 수 없어요.';

  @override
  String get photoUploadCameraTitle => '카메라로 촬영하기';

  @override
  String get photoUploadErrorRegisterFailed => '사진을 등록하지 못했습니다.';

  @override
  String get photoUploadFailureBadCertificate =>
      '서버와 안전하게 연결할 수 없어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadFailureBadRequest =>
      '서버가 등록 요청을 받아들이지 않았어요. 사진을 다시 선택해 주세요.';

  @override
  String get photoUploadFailureCancelled => '사진 전송이 중단됐어요.';

  @override
  String get photoUploadFailureConflict =>
      '지금은 이 사진을 등록할 수 없어요. 오늘 화면에서 등록 상태를 확인해 주세요.';

  @override
  String get photoUploadFailureConnection =>
      '서버에 연결하지 못했어요. Wi-Fi나 모바일 데이터 연결을 확인해 주세요.';

  @override
  String get photoUploadFailureConnectionTimeout =>
      '서버 연결 시간이 초과됐어요. 인터넷 연결을 확인하고 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadFailureContentTypeMismatch =>
      '파일 내용과 사진 형식이 일치하지 않아요. 다른 사진을 선택해 주세요.';

  @override
  String get photoUploadFailureDuplicate => '이미 등록한 사진이에요. 다른 사진을 선택해 주세요.';

  @override
  String photoUploadFailureFileSize(String size) {
    return '사진 용량 $size';
  }

  @override
  String get photoUploadFailureFileUnreadable =>
      '편집한 사진 파일을 읽을 수 없어요. 갤러리에서 사진을 다시 선택해 주세요.';

  @override
  String get photoUploadFailureForbidden => '현재 계정으로 사진을 등록할 수 없어요.';

  @override
  String get photoUploadFailureHeadlineBlocked => '이 사진은 올릴 수 없어요';

  @override
  String get photoUploadFailureHeadlineRetry => '아직 보내지 못했어요';

  @override
  String get photoUploadFailureImageSemantics => '업로드하지 못한 오늘의 장면';

  @override
  String get photoUploadFailureInvalidImage => '열 수 없는 사진이에요. 다른 사진을 선택해 주세요.';

  @override
  String get photoUploadFailureInvalidRatio => '사진을 4:5 비율로 다시 맞춘 뒤 등록해 주세요.';

  @override
  String get photoUploadFailureLater => '나중에';

  @override
  String get photoUploadFailureOnboardingRequired =>
      '가입 절차를 마친 뒤 사진을 등록할 수 있어요.';

  @override
  String get photoUploadFailureResolutionTooSmall =>
      '사진 해상도가 너무 낮아요. 더 선명한 원본 사진을 선택해 주세요.';

  @override
  String get photoUploadFailureResponseTimeout =>
      '서버 응답이 늦어 등록 결과를 확인하지 못했어요. 사진은 이미 등록됐을 수 있어요.';

  @override
  String get photoUploadFailureRetryNote => '다시 시도하면 오늘 등록됐는지부터 확인해요.';

  @override
  String get photoUploadFailureRetryUnconfirmed => '다시 시도했지만 등록을 확인하지 못했어요.';

  @override
  String get photoUploadFailureSendTimeout =>
      '사진 전송 시간이 초과됐어요. 연결이 안정적인 곳에서 다시 시도해 주세요.';

  @override
  String get photoUploadFailureServerError =>
      '서버에서 사진을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadFailureTitle => '사진 등록';

  @override
  String get photoUploadFailureTodayAlreadyExists =>
      '오늘은 이미 사진을 등록했어요. 오늘 화면에서 확인해 주세요.';

  @override
  String get photoUploadFailureTodayCheckFailed =>
      '오늘 등록 여부를 확인하지 못해 재전송하지 않았어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadFailureTooLarge =>
      '사진 용량이 너무 커요. 용량이 더 작은 사진을 선택해 주세요.';

  @override
  String get photoUploadFailureTooManyRequests =>
      '요청이 많아요. 잠시 기다린 뒤 다시 시도해 주세요.';

  @override
  String get photoUploadFailureTransformTimeout =>
      '서버 응답을 처리하는 시간이 길어져 등록 여부를 확인하지 못했어요.';

  @override
  String get photoUploadFailureUnauthorized => '로그인이 필요해요. 다시 로그인한 뒤 등록해 주세요.';

  @override
  String get photoUploadFailureUnknown => '등록 결과를 확인하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get photoUploadFailureUnsupportedFormat =>
      '지원하지 않는 사진 형식이에요. JPEG, PNG 또는 WEBP 사진을 선택해 주세요.';

  @override
  String get photoUploadLostPhotoRestoreFailed =>
      '선택했던 사진을 복구하지 못했어요. 다시 선택해 주세요.';

  @override
  String get photoUploadPlaceholderRatioNote => '4:5 세로 비율로 기록돼요.';

  @override
  String get photoUploadPlaceholderSemantics => '앨범에서 사진 고르기';

  @override
  String get photoUploadPlaceholderTitle => '사진 한 장';

  @override
  String get photoUploadPrivacyNote => '사진은 공개 피드에 게시되지 않아요.';

  @override
  String get photoUploadRecoveryLogin => '다시 로그인하기';

  @override
  String get photoUploadRecoveryRetry => '다시 시도하기';

  @override
  String postcardArchiveSectionReply(int count) {
    return '답장할 차례 $count';
  }

  @override
  String postcardArchiveSectionWaiting(int count) {
    return '답장을 기다리는 중 $count';
  }

  @override
  String get postcardArchiveTitle => '엽서함';

  @override
  String postcardArrivedFromScene(String title) {
    return '$title에서\n엽서가 왔어요';
  }

  @override
  String postcardArrivedFromSender(String name) {
    return '$name 님에게서\n엽서가 왔어요';
  }

  @override
  String get postcardComposeHint => '상대에게 건네고 싶은 마음을 적어주세요.';

  @override
  String get postcardComposePrivacyDetail => '보낸 후에는 수정하거나 취소할 수 없어요.';

  @override
  String get postcardComposePrivacyTitle => '이름과 촬영 정보는 공개되지 않아요.';

  @override
  String get postcardComposeTo => '낯선 이에게';

  @override
  String get postcardDetailLoadFailed => '엽서를 불러오지 못했어요.';

  @override
  String get postcardDetailManageTitle => '이 엽서 관리';

  @override
  String get postcardDetailNotFound => '엽서를 찾지 못했어요.';

  @override
  String get postcardDetailRecheckReply => '답장 가능 여부 다시 확인';

  @override
  String get postcardDetailReport => '이 엽서 신고';

  @override
  String get postcardDetailReportDescription => '신고 사유를 고르고 접수해요.';

  @override
  String get postcardDetailRetryMarkRead => '읽음 처리 다시 시도';

  @override
  String get postcardDetailTitle => '주고받은 엽서';

  @override
  String get postcardDetailViewMoment => '닮은 순간 보기';

  @override
  String get postcardDetailWaiting => '상대의 엽서를 기다리고 있어요.';

  @override
  String get postcardDetailWriteReply => '답장 쓰기';

  @override
  String get postcardEmptyAction => '순간들 보러 가기';

  @override
  String get postcardEmptyDetail => '닮은 순간을 발견하면 낯선 이에게 엽서를 쓸 수 있어요.';

  @override
  String get postcardEmptyTitle => '아직 주고받은 엽서가\n없어요';

  @override
  String get postcardEnvelopeOpen => '엽서 열기';

  @override
  String get postcardLanguageEn => '영어';

  @override
  String get postcardLanguageJa => '일본어';

  @override
  String get postcardLanguageKo => '한국어';

  @override
  String get postcardListInvalidNextPage => '엽서 목록의 다음 페이지가 올바르지 않습니다.';

  @override
  String get postcardLoadEarlier => '이전 엽서 더 보기';

  @override
  String get postcardLoadingMore => '엽서를 불러오는 중…';

  @override
  String postcardNewArrivalCaption(String date) {
    return '새 엽서 도착 · $date';
  }

  @override
  String get postcardNewBadge => '새 엽서';

  @override
  String get postcardOpenSealAction => '봉인을 뜯어 엽서 열기';

  @override
  String get postcardOpenSealHint => '봉인을 누르면 엽서가 열려요.';

  @override
  String get postcardOriginal => '원문';

  @override
  String get postcardQuietAction => '지난 엽서 다시 보기';

  @override
  String postcardQuietReplyCount(int count) {
    return '답장할 차례인 엽서가 $count장 있어요.';
  }

  @override
  String get postcardQuietTitle => '새로 도착한 엽서가\n없어요';

  @override
  String get postcardQuietWaitingDetail => '답장이 오면 여기에서 봉인을 뜯을 수 있어요.';

  @override
  String get postcardResponseEmpty => '엽서 응답이 비어 있습니다.';

  @override
  String get postcardResponseInvalidFormat => '엽서 응답 형식이 올바르지 않습니다.';

  @override
  String get postcardRetryFailedLoad => '불러오지 못한 엽서 다시 시도';

  @override
  String get postcardSentDetail => '다음 엽서는 상대가 보낼 차례예요.';

  @override
  String get postcardSentTitle => '엽서를 건넸어요';

  @override
  String get postcardShowOriginal => '원문 보기';

  @override
  String get postcardShowTranslation => '번역 보기';

  @override
  String postcardThreadPartnerName(String name) {
    return '$name 님';
  }

  @override
  String get postcardTranslated => '번역됨';

  @override
  String postcardTranslatedFrom(String language) {
    return '$language에서 번역됨';
  }

  @override
  String get postcardTranslating => '번역하는 중이에요';

  @override
  String get postcardTranslationRecheck => '다시 확인하기';

  @override
  String get postcardTranslationFailed => '번역하지 못해 원문으로 보여 드려요';

  @override
  String get postcardViewThread => '주고받은 엽서 보기';

  @override
  String get postcardViewThreadDescription => '이 사람과 나눈 엽서를 모두 보여 줘요.';

  @override
  String get postcardWriteErrorAlreadySent =>
      '앞서 보낸 엽서가 이미 전해졌어요. 지금 쓴 글은 보내지 않고 남겨 뒀어요.';

  @override
  String get postcardWriteErrorConflict => '이미 엽서를 보냈거나 처리 중인 요청입니다.';

  @override
  String get postcardWriteErrorContent => '엽서 내용을 확인해주세요.';

  @override
  String get postcardWriteErrorForbidden => '이 매칭에는 엽서를 보낼 수 없습니다.';

  @override
  String get postcardWriteErrorGeneric => '엽서를 보내는 중 오류가 발생했습니다. 다시 시도해주세요.';

  @override
  String get postcardWriteErrorLength => '엽서 내용은 1자 이상 200자 이하로 입력해주세요.';

  @override
  String get postcardWriteErrorMatchNotFound => '매칭 정보를 찾을 수 없습니다.';

  @override
  String get postcardWriteSend => '이 엽서 보내기';

  @override
  String get postcardWriteSendShort => '보내기';

  @override
  String postcardWriteTranslationHint(String language) {
    return '상대에게는 $language로 번역돼 전해져요.';
  }

  @override
  String get postcardWriteViewSent => '보낸 엽서 보기';

  @override
  String get profileAccountDelete => '회원 탈퇴';

  @override
  String get profileAccountDeleteCaption =>
      '모든 사진·매칭·엽서가 영구적으로 삭제되고 복구할 수 없어요.';

  @override
  String get profileAccountDeleteConfirmMessage =>
      '모든 사진·매칭·엽서가 영구적으로 삭제되며 복구할 수 없어요.';

  @override
  String get profileAccountDeleteConfirmTitle => '정말 탈퇴할까요?';

  @override
  String get profileAccountDeleteFailed => '회원 탈퇴에 실패했어요. 다시 시도해 주세요.';

  @override
  String get profileAccountDeleting => '탈퇴 처리 중...';

  @override
  String get profileAccountLoggingOut => '로그아웃 중...';

  @override
  String get profileAccountLoginInfoLoadFailedRetry =>
      '로그인 정보를 불러오지 못했어요. 다시 시도';

  @override
  String get profileAccountLoginInfoSection => '로그인 정보';

  @override
  String get profileAccountLogout => '로그아웃';

  @override
  String get profileAccountLogoutConfirmMessage => '다시 이용하려면 로그인이 필요해요.';

  @override
  String get profileAccountLogoutConfirmTitle => '로그아웃할까요?';

  @override
  String get profileAccountLogoutFailed => '로그아웃에 실패했어요. 다시 시도해 주세요.';

  @override
  String get profileAccountManageSection => '계정 관리';

  @override
  String get profileAccountTitle => '계정';

  @override
  String get profileAppInfoContact => '문의하기';

  @override
  String get profileAppInfoContactSubject => '[DALM 문의]';

  @override
  String get profileAppInfoPrivacyPolicyOpenFailed => '개인정보 처리방침을 열지 못했어요.';

  @override
  String get profileAppInfoTerms => '이용약관';

  @override
  String get profileAppInfoTermsOpenFailed => '이용약관을 열지 못했어요.';

  @override
  String get profileAppInfoTitle => '앱 정보';

  @override
  String profileAppInfoVersion(String version) {
    return '버전 $version';
  }

  @override
  String get profileAppInfoVersionFailed => '버전을 확인하지 못했어요.';

  @override
  String get profileAppInfoVersionLabel => '앱 버전';

  @override
  String get profileAppInfoVersionLoading => '버전 확인 중...';

  @override
  String profileCalendarDay(String month, int day) {
    return '$month월 $day일';
  }

  @override
  String profileCalendarDayRecorded(String month, int day) {
    return '$month월 $day일, 기록 있음';
  }

  @override
  String profileCalendarRecordedDays(String month, int days) {
    return '$month월 중 $days일 기록했어요';
  }

  @override
  String get profileCalendarReload => '달력 다시 불러오기';

  @override
  String get profileCalendarTitle => '기록 달력';

  @override
  String get profileErrorInvalidLoginProviderResponse =>
      '로그인 제공자 응답 형식이 올바르지 않습니다.';

  @override
  String get profileErrorInvalidProfileResponse => '프로필 응답 형식이 올바르지 않습니다.';

  @override
  String get profileErrorInvalidStats => '프로필 통계 형식이 올바르지 않습니다.';

  @override
  String get profileErrorLoginProviderLoadFailed => '로그인 제공자를 불러오지 못했습니다.';

  @override
  String get profileErrorProfileLoadFailed => '프로필을 불러오지 못했습니다.';

  @override
  String get profileIdentityFallbackName => '나';

  @override
  String get profileIdentityLoadFailed => '프로필을 불러오지 못했어요.';

  @override
  String profileIdentityRecordingSince(int year, String month) {
    return '$year년 $month월부터 기록 중';
  }

  @override
  String get profileLanguageServerNote => '서버에서 오는 일부 문구는 한국어로 보일 수 있어요.';

  @override
  String get profileLanguageSystem => '기기 설정 따르기';

  @override
  String get profileLanguageSystemValue => '기기 설정';

  @override
  String get profileLanguageTitle => '언어';

  @override
  String profileLifetimeCount(int count) {
    return '총 $count개의 장면을 기록했어요.';
  }

  @override
  String get profileLifetimeLoading => '기록을 불러오고 있어요.';

  @override
  String get profileLifetimeTitle => '지금까지의 기록';

  @override
  String get profileLifetimeViewMoments => '순간들 보러가기';

  @override
  String get profileLoginAppleAccount => 'Apple 계정';

  @override
  String get profileLoginConnected => '연결됨';

  @override
  String get profileLoginEmailPrivate => '이메일은 공개되지 않아요.';

  @override
  String get profileLoginKakaoAccount => '카카오 계정';

  @override
  String get profileMonthCardEmptyHeadline => '남긴 장면이 없어요.';

  @override
  String get profileMonthCardPendingDetail => '이번 달 사진이 3장 모이면 볼 수 있어요.';

  @override
  String get profileMonthCardPendingHeadline => '기록이 쌓이면\n나의 시선을 분석해드려요.';

  @override
  String profileMonthCardPhotoCount(int count) {
    return '사진 $count장';
  }

  @override
  String get profileMonthCardTooFewHeadline => '기록이 적어\n시선을 읽지 못했어요.';

  @override
  String profileMonthCardTopDetail(int count, String label, int share) {
    return '사진 $count장 · $label $share%';
  }

  @override
  String profileMonthCardTopHeadline(String label) {
    return '$label 장면을\n가장 자주 담았어요.';
  }

  @override
  String profileMonthName(String month) {
    return '$month월';
  }

  @override
  String get profileNotificationBlockedAllow => '알림 허용하기';

  @override
  String get profileNotificationBlockedMessage =>
      '휴대폰에서 DALM 알림이 허용되지 않아, 아래에서 켜 둔 알림도 오지 않아요.';

  @override
  String get profileNotificationBlockedOpenSettings => '설정 열기';

  @override
  String get profileNotificationLoadFailedRetry => '알림 설정을 불러오지 못했어요. 다시 시도';

  @override
  String get profileNotificationMatchDescription => '새로운 매칭이 발견되면 알려드려요.';

  @override
  String get profileNotificationMatchTitle => '평행한 순간 발견';

  @override
  String get profileNotificationPostcardDescription => '익명 엽서가 도착하면 알려드려요.';

  @override
  String get profileNotificationPostcardTitle => '새 엽서 도착';

  @override
  String get profileNotificationSaveFailed => '알림 설정을 저장하지 못했어요. 다시 시도해주세요.';

  @override
  String get profileNotificationSearchExpiredDescription =>
      '매칭 여부와 기록 보관을 알려드려요.';

  @override
  String get profileNotificationSearchExpiredTitle => '7일 탐색 종료';

  @override
  String get profileNotificationTimeQuietLabel => '방해 금지 시간';

  @override
  String get profileNotificationTimeQuietValue => '오후 11:00–오전 8:00';

  @override
  String get profileNotificationTimeRecordLabel => '기록 알림 시간';

  @override
  String get profileNotificationTimeRecordValue => '오후 9:00';

  @override
  String get profileNotificationTitle => '알림 설정';

  @override
  String get profileNotificationValidationDescription =>
      '사진 검증이 끝나면 결과를 알려드려요.';

  @override
  String get profileNotificationValidationTitle => '사진 분석 결과';

  @override
  String profilePhotoCount(int count) {
    return '$count장';
  }

  @override
  String profilePhotoCountCompact(int count) {
    return '$count장';
  }

  @override
  String get profilePrivacyDataUseDescription =>
      '개인을 식별할 수 없도록 처리한 일부 데이터가 서비스 개선에 활용될 수 있어요.';

  @override
  String get profilePrivacyDataUseHelper => '자세한 내용은 개인정보 처리방침에서 확인할 수 있어요.';

  @override
  String get profilePrivacyDataUseTitle => '서비스 개선을 위한 데이터 활용';

  @override
  String get profilePrivacyExifDescription => '날짜·기기·위치가 포함된 EXIF를 공유 전에 제거해요.';

  @override
  String get profilePrivacyExifHelper => '상대에게는 사진과 익명 번호만 보여요.';

  @override
  String get profilePrivacyExifTitle => '사진 촬영 정보 자동 제거';

  @override
  String get profilePrivacyMenuBlockedUsers => '차단된 익명 사용자';

  @override
  String get profilePrivacyMenuBlockedUsersCaption => '차단 목록을 확인하고 해제할 수 있어요.';

  @override
  String get profilePrivacyMenuHiddenPostcards => '숨긴 엽서';

  @override
  String get profilePrivacyMenuHiddenPostcardsCaption =>
      '다시 표시하거나 완전히 삭제할 수 있어요.';

  @override
  String get profilePrivacyMenuReports => '신고 내역';

  @override
  String get profilePrivacyMenuReportsCaption => '처리 상태와 결과를 확인할 수 있어요.';

  @override
  String get profilePrivacyTitle => '개인정보 및 안전';

  @override
  String profileSceneAnalyzedCount(int count) {
    return '분석한 사진 $count장';
  }

  @override
  String get profileSceneCategoryMood => '분위기';

  @override
  String get profileSceneCategoryObject => '사물';

  @override
  String get profileSceneCategoryScene => '장면';

  @override
  String profileSceneCellSemantics(String label, int count) {
    return '$label $count장';
  }

  @override
  String get profileSceneEmpty => '분석된 이미지 특징이 아직 없어요.';

  @override
  String get profileSceneFootnote => '매칭에 쓰인 이미지 특징을 달마다 모은 결과예요.';

  @override
  String profileSceneLead(String label) {
    return '가장 많이 담은 특징은 $label';
  }

  @override
  String profileSceneLeadSemantics(String label, int count, int percent) {
    return '가장 많이 담은 특징은 $label, $count장, 분석한 사진의 $percent%';
  }

  @override
  String profileSceneLeadWithCategory(String label, String category) {
    return '가장 많이 담은 특징은 $label · $category';
  }

  @override
  String profileSceneShare(int percent) {
    return '분석한 사진의 $percent%';
  }

  @override
  String get profileSceneTitle => '가장 많이 담은 장면';

  @override
  String get profileStatsFoundMoments => '발견한 순간';

  @override
  String get profileStatsReceivedPostcards => '받은 엽서';

  @override
  String get profileStatsRecordedScenes => '기록한 장면';

  @override
  String get profileTabTitle => '마이페이지';

  @override
  String get profileTimeEmpty => '기록 없음';

  @override
  String profileTimeMostly(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': '아침',
      'afternoon': '오후',
      'evening': '저녁',
      'night': '밤',
      'other': '',
    });
    return '주로 $_temp0에 기록했어요';
  }

  @override
  String profileTimePeakSemantics(int hour, int count) {
    return '가장 자주 기록한 시간 $hour시, $count장';
  }

  @override
  String profileTimePeakSentence(int from, int to, int count) {
    return '$from시부터 $to시 사이에 $count장을 올렸어요.';
  }

  @override
  String profileTimePeriodLabel(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': '아침',
      'afternoon': '오후',
      'evening': '저녁',
      'night': '밤',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String profileTimePeriodRange(String from, String to) {
    return '$from–$to시';
  }

  @override
  String get profileTimeTitle => '자주 머문 시간';

  @override
  String get profileVisionHeadlineAnalyzing => '이번 달의 기록을\n아직 분석하고 있어요.';

  @override
  String profileVisionHeadlinePastMonth(String month, int count) {
    return '$month월 $count개의 순간에\n나만의 시선이 담겼어요.';
  }

  @override
  String profileVisionHeadlineThisMonth(int count) {
    return '이번 달 $count개의 순간에\n나만의 시선이 담겼어요.';
  }

  @override
  String profileVisionHeadlineTooFewPast(String month) {
    return '$month월에는 기록이 적어\n시선을 읽지 못했어요.';
  }

  @override
  String profileVisionHeroMeta(int year, String month, int count) {
    return '$year년 $month월 · 사진 $count장';
  }

  @override
  String get profileVisionLoadFailedRetry => '월별 시선 요약을 불러오지 못했어요. 다시 시도';

  @override
  String profileVisionStatsFoundValue(int count) {
    return '$count개';
  }

  @override
  String get profileVisionStatsRecordedDaysLabel => '기록한 날';

  @override
  String profileVisionStatsRecordedDaysValue(int count) {
    return '$count일';
  }

  @override
  String get profileVisionStatsStreakLabel => '가장 긴 연속';

  @override
  String profileVisionStatsStreakValue(int count) {
    return '$count일';
  }

  @override
  String profileVisionTitleMonth(String month) {
    return '$month월의 시선';
  }

  @override
  String get profileVisionTitlePast => '지난 시선';

  @override
  String get profileVisionTitleThisMonth => '이번 달의 시선';

  @override
  String profileWeekdayMostOn(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '0': '일',
      '1': '월',
      '2': '화',
      '3': '수',
      '4': '목',
      '5': '금',
      '6': '토',
      'other': '',
    });
    return '$_temp0요일에 가장 많이';
  }

  @override
  String profileWeekdaySemantics(
    int sun,
    int mon,
    int tue,
    int wed,
    int thu,
    int fri,
    int sat,
  ) {
    return '요일별 기록: 일 $sun장, 월 $mon장, 화 $tue장, 수 $wed장, 목 $thu장, 금 $fri장, 토 $sat장';
  }

  @override
  String profileWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '0': '일',
      '1': '월',
      '2': '화',
      '3': '수',
      '4': '목',
      '5': '금',
      '6': '토',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get profileWeekdayTitle => '자주 기록한 요일';

  @override
  String get safetyAnonymousUser => '익명 사용자';

  @override
  String get safetyBlockDialogConfirm => '차단하기';

  @override
  String get safetyBlockDialogMessage =>
      '차단하면 서로의 사진이 다시 매칭되지 않으며 주고받은 엽서는 내 화면에서 숨겨져요.';

  @override
  String get safetyBlockDialogNoteUnblock =>
      '나 › 개인정보 및 안전 › 차단된 익명 사용자에서 해제할 수 있어요.';

  @override
  String get safetyBlockDialogNoteUnknown => '상대방은 차단 여부를 알 수 없어요.';

  @override
  String get safetyBlockDialogTitle => '상대방을 차단할까요?';

  @override
  String get safetyBlockErrorAlreadyBlocked => '이미 차단한 사용자입니다.';

  @override
  String get safetyBlockErrorCheckUser => '차단할 사용자 정보를 확인해주세요.';

  @override
  String get safetyBlockErrorGeneric => '사용자를 차단하지 못했어요.';

  @override
  String get safetyBlockErrorNotAllowed => '해당 사용자를 차단할 수 없습니다.';

  @override
  String get safetyBlockErrorNotFound => '차단할 사용자를 찾을 수 없습니다.';

  @override
  String safetyBlockedUserBlockedAt(String date) {
    return '$date 차단';
  }

  @override
  String get safetyBlockedUserUnblock => '차단 해제';

  @override
  String get safetyBlockedUsersDescription =>
      '차단된 사용자와는 사진이 매칭되지 않고 엽서를 주고받을 수 없어요.';

  @override
  String get safetyBlockedUsersEmpty => '차단한 사용자가 없어요.';

  @override
  String get safetyBlockedUsersErrorForbidden => '해당 요청을 처리할 권한이 없습니다.';

  @override
  String get safetyBlockedUsersErrorGeneric => '차단 사용자 정보를 처리하는 중 오류가 발생했습니다.';

  @override
  String get safetyBlockedUsersErrorNotFound => '해당 사용자를 찾을 수 없습니다.';

  @override
  String get safetyBlockedUsersInfoDescription =>
      '앞으로 다시 매칭될 수 있지만 이전 사진과 엽서는 자동 복원되지 않아요.';

  @override
  String get safetyBlockedUsersInfoHelper => '차단 해제 사실은 상대방에게 알려지지 않아요.';

  @override
  String get safetyBlockedUsersInfoTitle => '차단을 해제하면 어떻게 되나요?';

  @override
  String get safetyBlockedUsersTitle => '차단된 익명 사용자';

  @override
  String safetyDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get safetyHiddenErrorGeneric => '숨긴 항목을 처리하지 못했어요. 다시 시도해주세요.';

  @override
  String get safetyHiddenErrorMomentPagesRepeated => '숨긴 순간 목록의 페이지가 반복됩니다.';

  @override
  String get safetyHiddenErrorPostcardPagesRepeated => '숨긴 엽서 목록의 페이지가 반복됩니다.';

  @override
  String get safetyHiddenItemsInfoDescription =>
      '상대 사진과 서로의 결과가 발견 목록에 다시 나타나요.';

  @override
  String get safetyHiddenItemsInfoHelper => '상대방에게는 아무 알림도 전달되지 않아요.';

  @override
  String get safetyHiddenItemsInfoTitle => '다시 표시하면 어떻게 되나요?';

  @override
  String get safetyHiddenItemsTitle => '숨긴 항목';

  @override
  String get safetyHiddenMomentUntitled => '제목 없는 순간';

  @override
  String get safetyHiddenMomentsDescription =>
      '숨긴 순간은 다른 목록에 나타나지 않으며 언제든 되돌릴 수 있어요.';

  @override
  String get safetyHiddenMomentsEmpty => '숨긴 순간이 없어요.';

  @override
  String get safetyHiddenPostcardDeleteNotice =>
      '완전히 삭제하려면 엽서를 다시 표시한 뒤 삭제 메뉴를 이용해주세요.';

  @override
  String get safetyHiddenPostcardPhotoLabel => '숨긴 엽서의 사진';

  @override
  String get safetyHiddenPostcardsDescription =>
      '숨긴 엽서는 엽서함에서 보이지 않지만 삭제되지 않아요.';

  @override
  String get safetyHiddenPostcardsEmpty => '숨긴 엽서가 없어요.';

  @override
  String get safetyHiddenRestore => '다시 표시';

  @override
  String safetyHiddenTabMoments(int count) {
    return '숨긴 순간 $count';
  }

  @override
  String safetyHiddenTabPostcards(int count) {
    return '숨긴 엽서 $count';
  }

  @override
  String get safetyInquiryCopyEmail => '이메일 복사';

  @override
  String get safetyInquiryDescription => '신고 처리와 관련해 궁금한 점이 있다면 문의해주세요.';

  @override
  String get safetyInquiryEmailAppUnavailable => '이메일 앱을 열 수 없어 문의 주소를 복사했어요.';

  @override
  String safetyInquiryEmailBody(String number) {
    return '신고 번호: 신고 $number\n\n문의 내용을 작성해주세요.';
  }

  @override
  String get safetyInquiryEmailCopied => '문의 이메일 주소를 복사했어요.';

  @override
  String get safetyInquiryEmailLabel => '문의 이메일';

  @override
  String get safetyInquiryEmailSubject => '[DALM 문의] 신고 내역 관련 문의';

  @override
  String get safetyInquiryOpenEmailApp => '이메일 앱 열기';

  @override
  String get safetyInquiryReportNumberLabel => '신고 번호';

  @override
  String get safetyReportCompleteBlockToo => '이 사용자도 차단하기';

  @override
  String get safetyReportCompleteDescription => '사진은 바로 숨겨요. 운영팀이 내용을 확인할게요.';

  @override
  String get safetyReportCompleteHeadline => '신고가 접수됐어요.';

  @override
  String get safetyReportCompleteTitle => '신고 완료';

  @override
  String get safetyReportDescriptionHint => '추가 설명을 입력할 수 있어요. (선택)';

  @override
  String get safetyReportDetailFooterBlocked => '신고와 함께 상대를 차단했어요.';

  @override
  String get safetyReportDetailFooterChecking => '접수된 신고 대상을 확인하고 있어요.';

  @override
  String get safetyReportDetailFooterHidden => '신고 후 내 목록에서 숨김 처리됐어요.';

  @override
  String get safetyReportDetailNoViolationDescription =>
      '운영 정책 위반 사항을 확인하지 못했어요.';

  @override
  String get safetyReportDetailNoViolationTitle => '신고 검토가 완료됐어요.';

  @override
  String get safetyReportDetailProcessSection => '처리 과정';

  @override
  String get safetyReportDetailResolvedDescription => '운영 정책을 위반한 대상으로 확인했어요.';

  @override
  String get safetyReportDetailResolvedTitlePhoto => '신고한 사진에 조치가 완료됐어요.';

  @override
  String get safetyReportDetailResolvedTitlePostcard => '신고한 엽서에 조치가 완료됐어요.';

  @override
  String get safetyReportDetailResolvedTitleUnknown => '신고 대상에 조치가 완료됐어요.';

  @override
  String get safetyReportDetailResolvedTitleUser => '신고한 사용자에 조치가 완료됐어요.';

  @override
  String get safetyReportDetailReviewingDescription => '운영팀에서 신고 내용을 검토하고 있어요.';

  @override
  String get safetyReportDetailReviewingTitle => '신고 내용을 확인하고 있어요.';

  @override
  String get safetyReportDetailStepCurrent => '현재 상태';

  @override
  String get safetyReportDetailStepReceivedDescription => '신고 내용을 접수했어요.';

  @override
  String get safetyReportDetailStepReceivedTitle => '신고 접수';

  @override
  String get safetyReportDetailStepResolvedDescription =>
      '신고 대상에 필요한 조치를 완료했어요.';

  @override
  String get safetyReportDetailTargetSection => '신고 대상';

  @override
  String get safetyReportDetailTitle => '신고 내역 상세';

  @override
  String safetyReportDisplayId(String segment) {
    return '신고 $segment';
  }

  @override
  String get safetyReportErrorCheckContent => '신고 내용을 확인해주세요.';

  @override
  String get safetyReportErrorDetailTooLong => '추가 설명은 1,000자 이하로 입력해주세요.';

  @override
  String get safetyReportErrorDuplicate => '이미 접수된 신고입니다.';

  @override
  String get safetyReportErrorGeneric => '신고를 접수하는 중 오류가 발생했습니다. 다시 시도해주세요.';

  @override
  String get safetyReportErrorNotAllowed => '이 대상을 신고할 수 없어요.';

  @override
  String get safetyReportErrorNotFound => '신고 대상을 찾을 수 없어요.';

  @override
  String get safetyReportFalseWarning => '허위 신고가 반복되면 서비스 이용이 제한될 수 있어요.';

  @override
  String get safetyReportHelpContact => '문의하기';

  @override
  String get safetyReportHelpTitle => '추가로 불편한 점이 있나요?';

  @override
  String get safetyReportHiddenUntilReviewed => '신고하면 검토가 끝날 때까지 숨겨져요.';

  @override
  String safetyReportHistoryCardSemantic(String reason, String status) {
    return '$reason, $status';
  }

  @override
  String get safetyReportHistoryDescription =>
      '사진과 엽서는 신고 즉시 숨겨지고 처리 결과를 알림으로 알려드려요.';

  @override
  String get safetyReportHistoryEmpty => '접수한 신고가 없어요.';

  @override
  String get safetyReportHistoryErrorCheckInfo => '신고 정보를 확인해주세요.';

  @override
  String get safetyReportHistoryErrorForbidden => '신고 내역을 확인할 권한이 없습니다.';

  @override
  String get safetyReportHistoryErrorGeneric => '신고 내역을 처리하는 중 오류가 발생했습니다.';

  @override
  String get safetyReportHistoryErrorNotFound => '신고 내역을 찾을 수 없습니다.';

  @override
  String get safetyReportHistoryHiddenLabel => '숨김 처리';

  @override
  String safetyReportHistoryMeta(String id, String date) {
    return '$id · $date 접수';
  }

  @override
  String get safetyReportHistoryTitle => '신고 내역';

  @override
  String safetyReportPhotoOwner(String name) {
    return '$name의 사진';
  }

  @override
  String get safetyReportPhotoSemantic => '신고 대상 사진';

  @override
  String get safetyReportProcessingTimeDefault => '최대 24시간';

  @override
  String get safetyReportQuestion => '어떤 문제가 있었나요?';

  @override
  String get safetyReportQuestionHint => '가장 가까운 사유 하나를 선택해주세요.';

  @override
  String get safetyReportReasonAdvertisement => '광고 또는 외부 연락처 유도';

  @override
  String get safetyReportReasonHateOrDiscrimination => '혐오 또는 차별적 내용';

  @override
  String get safetyReportReasonImpersonation => '타인의 사진 도용';

  @override
  String get safetyReportReasonInappropriatePhoto => '불쾌하거나 부적절한 사진';

  @override
  String get safetyReportReasonOffensivePostcard => '불쾌하거나 부적절한 엽서';

  @override
  String get safetyReportReasonOther => '기타';

  @override
  String get safetyReportReasonPersonalInformation => '개인정보 노출';

  @override
  String get safetyReportReasonSexualOrViolent => '선정적이거나 폭력적인 내용';

  @override
  String get safetyReportReasonUnknown => '신고 사유 확인 중';

  @override
  String get safetyReportReporterPrivate => '상대에게 신고자 정보는 공개되지 않아요.';

  @override
  String get safetyReportResultEstimateLabel => '처리 예상';

  @override
  String get safetyReportResultNotice => '검토 결과는 알림으로 알려드릴게요.';

  @override
  String get safetyReportResultNumberLabel => '접수 번호';

  @override
  String get safetyReportStatusNoViolation => '위반 없음';

  @override
  String get safetyReportStatusResolved => '조치 완료';

  @override
  String get safetyReportStatusReviewing => '검토 중';

  @override
  String get safetyReportSubmit => '신고 접수하기';

  @override
  String get safetyReportTargetPhoto => '신고한 사진';

  @override
  String get safetyReportTargetPostcard => '신고한 엽서';

  @override
  String get safetyReportTargetUnknown => '신고 대상';

  @override
  String get safetyReportTargetUser => '신고한 사용자';

  @override
  String get safetyReportTitlePhoto => '사진 신고';

  @override
  String get safetyReportTitlePostcard => '엽서 신고';

  @override
  String get safetyReportTitleUser => '사용자 신고';
}
