// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authLoginAccountRestricted =>
      'This account is currently restricted.';

  @override
  String get authLoginAccountWithdrawn => 'This account has been deleted.';

  @override
  String get authLoginAgreeAndLogin => 'Agree and log in';

  @override
  String get authLoginAppleAuthFailed =>
      'Apple couldn\'t verify your account. Please try again.';

  @override
  String get authLoginAppleButton => 'Sign in with Apple';

  @override
  String get authLoginAppleFailed =>
      'Couldn\'t sign in with Apple. Please try again.';

  @override
  String get authLoginAppleTemporarilyUnavailable =>
      'We\'re having trouble reaching Sign in with Apple. Please try again in a moment.';

  @override
  String get authLoginAppleUnavailable =>
      'Sign in with Apple isn\'t available right now.';

  @override
  String get authLoginConsentAge => '[Required] I am 14 or older';

  @override
  String get authLoginConsentGemini =>
      '[Required] I agree to my photos being sent to Google Gemini to create AI titles and match descriptions';

  @override
  String get authLoginConsentGeminiReference => 'Privacy Policy, sections 6–8';

  @override
  String get authLoginConsentPrivacy =>
      '[Required] I agree to the collection and use of my personal information as described in the Privacy Policy';

  @override
  String authLoginConsentSentence(String terms, String privacy) {
    return 'Please review DALM\'s $terms\nand $privacy before you log in.';
  }

  @override
  String get authLoginConsentSheetMessage =>
      'Before you log in, please review the Terms of Service and Privacy Policy.';

  @override
  String get authLoginConsentSheetTitle => 'Agree to continue';

  @override
  String get authLoginConsentTerms =>
      '[Required] I agree to the Terms of Service';

  @override
  String get authLoginFailed => 'Login failed.';

  @override
  String get authLoginHeadline => 'Your day is ready\nto find its parallel.';

  @override
  String get authLoginInvalidResponse =>
      'The login response was in an unexpected format.';

  @override
  String get authLoginKakaoButton => 'Log in with Kakao';

  @override
  String get authLoginKakaoFailed =>
      'Couldn\'t log in with Kakao. Please try again.';

  @override
  String get authLoginLinkOpenFailed => 'Couldn\'t open the page.';

  @override
  String authLoginOpenLink(String label) {
    return 'Open $label';
  }

  @override
  String get authLoginPhotoLabelWithinSevenDays => 'Within 7 days';

  @override
  String get authLoginTermsOfService => 'Terms of Service';

  @override
  String get authSessionExpired =>
      'Your login has expired. Please log in again.';

  @override
  String get commonBack => 'Back';

  @override
  String get commonBackToMoments => 'Back to Moments';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonChooseAnotherPhoto => 'Choose another photo';

  @override
  String get commonClose => 'Close';

  @override
  String get commonComposition => 'Framing';

  @override
  String get commonConfirm => 'OK';

  @override
  String commonDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '$days day left',
    );
    return '$_temp0';
  }

  @override
  String get commonEmptyServerResponse =>
      'The server returned an empty response.';

  @override
  String get commonFoundMoment => 'We found a similar moment.';

  @override
  String get commonInvalidServerData =>
      'The server returned data in an unexpected format.';

  @override
  String get commonMore => 'More';

  @override
  String get commonMyScene => 'My scene';

  @override
  String get commonPhotoCheckFailed => 'Couldn\'t check the photo';

  @override
  String get commonPhotoLoadFailed => 'Couldn\'t load the photo';

  @override
  String get commonPrivacyPolicy => 'Privacy Policy';

  @override
  String get commonReceivedPostcard => 'Received postcard';

  @override
  String get commonRefreshFailed => 'Couldn\'t refresh.';

  @override
  String get commonReportAlsoBlocks =>
      'Once your report is received, this person is blocked too.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonSearching => 'Searching';

  @override
  String get commonSearchingForMoment => 'Seeking a likeness.';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonSelected => 'Selected';

  @override
  String get commonSentPostcard => 'Sent postcard';

  @override
  String get commonStrangerScene => 'A stranger\'s scene';

  @override
  String get commonToday => 'Today';

  @override
  String get commonTodaysPhoto => 'Today\'s photo';

  @override
  String get commonTodaysRecord => 'Today\'s record';

  @override
  String get commonWritePostcard => 'Write a postcard';

  @override
  String get coreAppBarNotifications => 'Notifications';

  @override
  String get coreAuthAccessTokenReadFailed =>
      'Couldn\'t read the access token.';

  @override
  String get coreAuthRefreshTokenMissing => 'There is no saved refresh token.';

  @override
  String get coreAuthTokenRefreshEmptyResponse =>
      'The token refresh response was empty.';

  @override
  String get coreAuthTokenRefreshFailed => 'Couldn\'t refresh the token.';

  @override
  String get coreAuthTokenRefreshInvalidData =>
      'The token refresh response was in an unexpected format.';

  @override
  String get coreBootstrapFailed => 'We couldn\'t get the app ready.';

  @override
  String get coreLoading => 'Loading';

  @override
  String get coreLoadingContent => 'Loading';

  @override
  String get coreNavMe => 'Me';

  @override
  String get coreNavMoments => 'Moments';

  @override
  String get coreNavPostcards => 'Postcards';

  @override
  String get coreNetworkBadCertificate =>
      'The server\'s security certificate couldn\'t be verified.';

  @override
  String get coreNetworkCancelled => 'The request was cancelled.';

  @override
  String get coreNetworkConnectionError =>
      'Please check your network connection.';

  @override
  String get coreNetworkConnectionTimeout =>
      'The connection to the server timed out.';

  @override
  String get coreNetworkReceiveTimeout =>
      'The server took too long to respond.';

  @override
  String get coreNetworkRequestFailed => 'The server request failed.';

  @override
  String get coreNetworkSendTimeout => 'Sending the request timed out.';

  @override
  String get coreNetworkTransformTimeout =>
      'Processing the response timed out.';

  @override
  String get coreNetworkUnknownError => 'An unknown error occurred.';

  @override
  String get corePhotoLoading => 'Loading photo';

  @override
  String get corePhotoPairHiddenLabel => 'A stranger\'s scene,\nstill hidden';

  @override
  String coreProgressDayLabel(int day) {
    return 'Day $day';
  }

  @override
  String coreProgressDayLabelEnded(int day) {
    return 'Day $day · Ended';
  }

  @override
  String dateDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '$days day ago',
    );
    return '$_temp0';
  }

  @override
  String dateMonthDay(String month, int day) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '',
    });
    return '$_temp0 $day';
  }

  @override
  String dateYearMonth(int year, String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '',
    });
    return '$_temp0 $year';
  }

  @override
  String dateYearMonthDay(int year, String month, int day) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '',
    });
    return '$_temp0 $day, $year';
  }

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get homeAccordionHintDetail => 'View details';

  @override
  String get homeAccordionHintEnlarge => 'View larger';

  @override
  String get homeAccordionHintExpand => 'Expand';

  @override
  String get homeDataLoadFailed => 'Couldn\'t load home data.';

  @override
  String get homeEmptySearchingBody =>
      'Keep a photo and we\'ll search for a similar one for 7 days.';

  @override
  String get homeEmptySearchingTitle =>
      'We\'re not looking for a similar moment yet.';

  @override
  String get homeLoadFailed => 'Couldn\'t load your home screen.';

  @override
  String homeMomentStamp(String date, int day) {
    return '$date  ·  Day $day';
  }

  @override
  String get homeNotificationsTooltip => 'Notifications';

  @override
  String get homeNotificationsUnreadTooltip => 'Unread notifications';

  @override
  String get homeOpenSimilarMoment => 'Open similar moment';

  @override
  String homeRecentMatchFoundStamp(String when) {
    return '$when · Similar moment found';
  }

  @override
  String homeRecentMatchNewCount(int count) {
    return '$count new';
  }

  @override
  String get homeRecentMatchSectionLabel => 'Recent match';

  @override
  String homeRecentMatchSemantics(String title) {
    return '$title, open the similar moment';
  }

  @override
  String homeSearchingCardDaySemantics(int day) {
    return 'Day $day of the search';
  }

  @override
  String get homeSearchingMomentsTitle => 'Moments in search';

  @override
  String homeSearchingSectionCount(int count) {
    return '$count';
  }

  @override
  String get homeSearchingSectionTitle => 'Looking for a parallel moment';

  @override
  String get homeSectionLoadFailed => 'Couldn\'t load this.';

  @override
  String get homeTodayAnalyzing => 'Analyzing photo';

  @override
  String get homeTodayCannotRegister => 'You can\'t upload a photo right now.';

  @override
  String get homeTodayChooseAnother => 'Please choose another photo.';

  @override
  String get homeTodayLoadFailed => 'Couldn\'t load today\'s photo.';

  @override
  String get homeTodayMatchedTitle => 'Found a similar moment';

  @override
  String get homeTodayPrompt => 'What scene will you keep today?';

  @override
  String get homeTodayRejectedTitle => 'This scene can\'t be kept';

  @override
  String get homeTodayRetryLater =>
      'Please try uploading it again in a moment.';

  @override
  String get homeTodayReupload => 'Upload the photo again';

  @override
  String get homeTodaySearchingTitle => 'You kept today\'s scene';

  @override
  String homeTodayStamp(String date) {
    return 'Today  ·  $date';
  }

  @override
  String get homeTodayUpload => 'Upload today\'s photo';

  @override
  String get homeTodayUploadFailedTitle => 'Couldn\'t send your photo';

  @override
  String get homeTodayUploadRetrying => 'Connection unstable, sending again';

  @override
  String homeTodayUploading(int percent) {
    return 'Uploading $percent%';
  }

  @override
  String get homeTodayUploadingTitle => 'Uploading today\'s scene';

  @override
  String get homeTodayValidatingTitle => 'Looking over today\'s scene';

  @override
  String get homeTodayWhySimilar => 'Why they look alike';

  @override
  String get matchDetailExplanationUnavailable =>
      'We can\'t show why these matched yet.';

  @override
  String matchDetailFoundOn(String date) {
    return 'Found · $date';
  }

  @override
  String get matchDetailHeadline => 'Far apart, you both\nsaw a similar moment';

  @override
  String get matchDetailInvalidData =>
      'The match details came back in an unexpected format.';

  @override
  String get matchDetailLoadFailed => 'We couldn\'t load this similar moment.';

  @override
  String get matchDetailRatePrompt => 'Do these two scenes look alike?';

  @override
  String get matchDetailSheetTitle => 'This similar moment';

  @override
  String get matchDetailTitle => 'Similar moment';

  @override
  String get matchDetailUnavailable => 'Match details aren\'t available yet.';

  @override
  String get matchEvaluationAnonymousUser => 'Anonymous user';

  @override
  String get matchEvaluationHideFailed =>
      'We couldn\'t hide this moment. Please try again.';

  @override
  String get matchEvaluationLoadFailed => 'We couldn\'t load this match.';

  @override
  String get matchEvaluationOptionNotSimilarDescription =>
      'I\'d rather not get results like this next time.';

  @override
  String get matchEvaluationOptionNotSimilarTitle => 'Not similar at all';

  @override
  String get matchEvaluationOptionSomewhatSimilarDescription =>
      'Some features feel alike.';

  @override
  String get matchEvaluationOptionSomewhatSimilarTitle => 'Somewhat similar';

  @override
  String get matchEvaluationOptionUnsureDescription =>
      'It\'s hard to tell what\'s similar.';

  @override
  String get matchEvaluationOptionUnsureTitle => 'Not sure';

  @override
  String get matchEvaluationOptionVerySimilarDescription =>
      'The light, composition, and mood all feel alike.';

  @override
  String get matchEvaluationOptionVerySimilarTitle => 'Very similar';

  @override
  String get matchEvaluationPrivateNotice =>
      'Your rating isn\'t shared with the other person.';

  @override
  String get matchEvaluationPurpose =>
      'Your rating helps us find better matches next time.';

  @override
  String get matchEvaluationQuestion => 'How similar are these two scenes?';

  @override
  String get matchEvaluationSaveFailed =>
      'We couldn\'t save your rating. Please try again.';

  @override
  String get matchEvaluationSaved => 'Your rating was sent.';

  @override
  String get matchEvaluationSubmit => 'Send rating';

  @override
  String get matchEvaluationSubmitting => 'Sending rating...';

  @override
  String get matchEvaluationTitle => 'Rate this match';

  @override
  String get matchManagementBlock => 'Block anonymous user';

  @override
  String get matchManagementBlockDescription =>
      'Your photos won\'t be matched with each other again.';

  @override
  String get matchManagementHide => 'Hide this moment';

  @override
  String get matchManagementHideDescription =>
      'Hides it from your list. You can show it again anytime.';

  @override
  String get matchManagementRate => 'Rate this match';

  @override
  String get matchManagementReportPhoto => 'Report photo';

  @override
  String get matchManagementReportPhotoDescription =>
      'Review the photo and your reason for reporting.';

  @override
  String get matchNotFound => 'We couldn\'t find this match.';

  @override
  String get matchPhotoInfoInvalid => 'The match photo information is invalid.';

  @override
  String get matchPostcardBlocked => 'You can\'t send a postcard right now';

  @override
  String get matchPostcardWaitingFirstDescription =>
      'They shared first, so it\'s their turn to write.';

  @override
  String get matchPostcardWaitingFirstTitle =>
      'Waiting for their first postcard';

  @override
  String get matchPostcardWaitingReplyDescription =>
      'You sent a postcard. Now it\'s their turn.';

  @override
  String get matchPostcardWaitingReplyTitle => 'Waiting for their reply';

  @override
  String get matchPostcardYourTurn => 'It\'s your turn to send a postcard.';

  @override
  String get matchReportUser => 'Report user';

  @override
  String get matchRevealHeadline => 'We found a similar moment in your day.';

  @override
  String get matchRevealOpen => 'See why they\'re alike';

  @override
  String get matchSimilarityColor => 'Color';

  @override
  String get matchSimilarityMood => 'Mood';

  @override
  String get matchSimilarityObjects => 'Objects';

  @override
  String get matchSimilarityScene => 'Scene';

  @override
  String matchSimilaritySemanticsItem(String label, String value) {
    return '$label $value';
  }

  @override
  String matchSimilaritySemanticsLabel(String summary) {
    return 'Similarity: $summary';
  }

  @override
  String matchUnsupportedPostcardPermission(String value) {
    return 'Unsupported postcard sending status: $value';
  }

  @override
  String momentDateWithDay(String date, int day) {
    return '$date · Day $day';
  }

  @override
  String get momentDeleteDialogConfirm => 'Stop search and delete';

  @override
  String get momentDeleteDialogIrreversible =>
      'Deleted photos can\'t be restored in the app.';

  @override
  String get momentDeleteDialogKeep => 'Keep searching';

  @override
  String get momentDeleteDialogMessage =>
      'Once deleted, the photo won\'t be used to look for similar scenes.';

  @override
  String get momentDeleteDialogNoteNoMatch =>
      'This scene won\'t be matched anymore';

  @override
  String get momentDeleteDialogNoteRemoved =>
      'The photo is removed from your moments';

  @override
  String get momentDeleteDialogNoteSearchStops =>
      'The search for this photo stops';

  @override
  String get momentDeleteDialogTitle => 'Stop the search\nfor this scene?';

  @override
  String get momentDeleteFailed => 'We couldn\'t delete it. Please try again.';

  @override
  String get momentDeletePhotoSemantics => 'Photo to delete';

  @override
  String get momentDeletedBody =>
      'The photo is deleted, and the search for similar scenes with it has stopped too.';

  @override
  String get momentDeletedHeadline => 'You let this scene go.';

  @override
  String get momentDeletedManageTitle => 'Manage moment';

  @override
  String get momentDeletedNextRecordAvailable => 'Available today';

  @override
  String get momentDeletedNextRecordCheckToday => 'See the Today tab';

  @override
  String get momentDeletedNextRecordLabel => 'Next record';

  @override
  String get momentDeletedNextRecordUnavailable => 'Unavailable today';

  @override
  String get momentDeletedSearchLabel => 'Scene search';

  @override
  String get momentDeletedSelectedPhoto => 'Selected photo';

  @override
  String get momentDeletedStatusDeleted => 'Deleted';

  @override
  String get momentDeletedStatusStopped => 'Stopped';

  @override
  String momentDetailDateTime(String month, int day, String time) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '',
    });
    return '$_temp0 $day, $time';
  }

  @override
  String get momentDetailExpiredArchivedNote =>
      'It\'s kept under Past moments in Moments.';

  @override
  String get momentDetailExpiredHeadline =>
      'This time, we didn\'t come across a parallel moment.';

  @override
  String get momentDetailExpiredProgressSemantics =>
      '7-day search ended, no match';

  @override
  String get momentDetailExpiredStillYours =>
      'Still, this scene remains part of your day.';

  @override
  String get momentDetailLoadFailed => 'We couldn\'t load this moment.';

  @override
  String get momentDetailMatchedBody =>
      'The photo you kept has connected with a similar scene.';

  @override
  String momentDetailMetaFound(String dateTime) {
    return '$dateTime · Found';
  }

  @override
  String momentDetailMetaPast(String dateTime) {
    return '$dateTime · Past moment · 7-day search';
  }

  @override
  String momentDetailMetaSearching(String dateTime, int day) {
    return '$dateTime · Searching, day $day';
  }

  @override
  String get momentDetailNotFound => 'We couldn\'t find this moment.';

  @override
  String get momentDetailPhotoSemantics => 'The photo I kept';

  @override
  String get momentDetailPrivacyNote =>
      'Your photo\'s capture details aren\'t shown to the other person.';

  @override
  String momentDetailProgressSemantics(int day) {
    return 'Day $day of the 7-day search';
  }

  @override
  String get momentDetailRowPeriod => 'Search period';

  @override
  String get momentDetailRowPeriodMatched => 'Matched';

  @override
  String get momentDetailRowPeriodRecent => 'Last 7 days';

  @override
  String get momentDetailRowResult => 'Search result';

  @override
  String get momentDetailRowResultUnmatched => 'No match';

  @override
  String get momentDetailRowStatus => 'Status';

  @override
  String get momentDetailRowStatusComparing => 'Comparing framing, light, mood';

  @override
  String get momentDetailRowStatusFound => 'Similar scene found';

  @override
  String get momentDetailSearchingHeadline =>
      'We\'re looking for a scene\nlike the moment you kept.';

  @override
  String momentDetailSearchingHeadlineTitledEul(String title) {
    return 'We\'re looking for a scene\nlike “$title”.';
  }

  @override
  String momentDetailSearchingHeadlineTitledReul(String title) {
    return 'We\'re looking for a scene\nlike “$title”.';
  }

  @override
  String get momentDetailTitle => 'My moment';

  @override
  String momentExpiredCardDateLabel(String date) {
    return '$date · 7-day search';
  }

  @override
  String get momentExpiredCardEnded => 'The 7-day search has ended.';

  @override
  String get momentExpiredCardFallbackTitle => 'Past moment';

  @override
  String momentExpiredCardSemantics(String title) {
    return '$title, 7-day search ended, view the scene again';
  }

  @override
  String get momentExpiredCardViewAgain => 'View the scene again';

  @override
  String get momentExpiredListEmptyBody =>
      'Photos whose search has ended\nwill be kept safely here.';

  @override
  String get momentExpiredListLoadFailed =>
      'We couldn\'t load your past moments.';

  @override
  String get momentGalleryMatchedFallbackTitle => 'Similar moment';

  @override
  String get momentGalleryPostcardNew => 'New postcard';

  @override
  String get momentGalleryPostcardWaiting => 'Waiting';

  @override
  String get momentGalleryRecordedFallbackTitle => 'Your scene';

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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '$days day left',
    );
    return '$date, $title, $_temp0';
  }

  @override
  String get momentKeptFallbackTitle => 'A moment kept in memory';

  @override
  String get momentListInvalidData =>
      'The moment list came back in an unexpected format.';

  @override
  String get momentListInvalidNextPage =>
      'The next page of the moment list came back with invalid information.';

  @override
  String get momentListLoadFailed => 'Couldn\'t load your moments.';

  @override
  String get momentLoadMore => 'Show more';

  @override
  String get momentLoadMoreFailed => 'We couldn\'t load more moments.';

  @override
  String get momentLoadingMore => 'Loading…';

  @override
  String get momentManageDeleteDescription =>
      'Deletes the photo and stops the search for this scene.';

  @override
  String get momentManageDeleteNote =>
      'Once a photo is matched, it can\'t be deleted from this menu.';

  @override
  String get momentManageDeleteTitle => 'Stop search and delete photo';

  @override
  String get momentManageNotificationDescription =>
      'Applies to match and end-of-search notifications for all your moments.';

  @override
  String get momentManageNotificationLoadFailed =>
      'We couldn\'t load your notification settings.';

  @override
  String get momentManageNotificationLoading => 'Loading notification settings';

  @override
  String get momentManageNotificationMixed =>
      'Your two notification settings differ right now. Turn this on to get both.';

  @override
  String get momentManageNotificationSaveFailed =>
      'We couldn\'t save your notification settings. Please try again.';

  @override
  String get momentManageNotificationTitle => 'Search result notifications';

  @override
  String get momentManageSheetTitle => 'Manage this photo';

  @override
  String get momentManagementInvalidData =>
      'The photo management response came back in an unexpected format.';

  @override
  String get momentManagementRequestFailed =>
      'Couldn\'t complete the photo management request.';

  @override
  String momentMatchedCardDateLabel(String date, String ago) {
    return '$date · $ago';
  }

  @override
  String get momentMatchedCardPostcardBlocked =>
      'You can\'t send a postcard right now';

  @override
  String get momentMatchedCardPostcardNotSent => 'Try sending a postcard';

  @override
  String get momentMatchedCardPostcardReceived => 'A new postcard has arrived';

  @override
  String get momentMatchedCardPostcardReceivedRead =>
      'The postcard you received is saved';

  @override
  String get momentMatchedCardPostcardSent => 'You sent a postcard';

  @override
  String get momentMatchedCardPostcardUnknown => 'Take a look at the postcards';

  @override
  String get momentMatchedCardPostcardWaiting => 'Waiting for their postcard';

  @override
  String get momentMatchedCardView => 'View the parallel moment';

  @override
  String get momentMatchedDataMissing =>
      'Match details are missing for a matched moment.';

  @override
  String get momentMatchedListEmptyBody =>
      'When we find similar moments,\nwe\'ll gather them here.';

  @override
  String get momentMatchedListEmptyTitle => 'No moments found.';

  @override
  String get momentMatchedListHint =>
      'Tap the two scenes to see the match details and postcards.';

  @override
  String get momentMatchedListLoadFailed =>
      'We couldn\'t load your found moments.';

  @override
  String get momentMonthAll => 'All time';

  @override
  String momentMonthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      '12': 'Dec',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get momentMonthNextYear => 'Next year';

  @override
  String get momentMonthPreviousYear => 'Previous year';

  @override
  String get momentMonthSheetTitle => 'Choose a period';

  @override
  String momentMonthYear(int year) {
    return '$year';
  }

  @override
  String get momentMonthlySummaryInvalidData =>
      'The monthly perspective summary came back in an unexpected format.';

  @override
  String get momentMonthlySummaryLoadFailed =>
      'Couldn\'t load the monthly perspective summary.';

  @override
  String get momentPageTitle => 'Moments';

  @override
  String get momentSearchingCardFallbackTitle => 'Photo in search';

  @override
  String momentSearchingCardSemantics(String title, int day, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '$days day left',
    );
    return '$title, day $day, $_temp0';
  }

  @override
  String get momentSearchingDataMissing =>
      'Search progress details are missing for a moment in search.';

  @override
  String get momentSearchingListEmptyBody =>
      'Once you keep today\'s photo,\nwe\'ll look for a similar moment.';

  @override
  String get momentSearchingListLoadFailed =>
      'We couldn\'t load your moments in search.';

  @override
  String get momentSectionFound => 'Found';

  @override
  String momentSectionFoundCount(int count) {
    return 'Found $count';
  }

  @override
  String get momentSectionFoundEmpty => 'No moments found yet.';

  @override
  String get momentSectionPast => 'Past moments';

  @override
  String momentSectionPastCount(int count) {
    return 'Past moments $count';
  }

  @override
  String get momentSectionPastEmpty => 'No past moments.';

  @override
  String momentSectionSearchingCount(int count) {
    return 'Searching $count';
  }

  @override
  String get momentSectionSearchingEmpty => 'No moments in search right now.';

  @override
  String get momentUnmatchedStillYours =>
      'Photos that didn\'t connect still remain as part of your day.';

  @override
  String momentUnsupportedStatus(String status) {
    return 'Unsupported moment status: $status';
  }

  @override
  String get notificationDataListLoadFailed =>
      'Couldn\'t load the notification list.';

  @override
  String get notificationDataMarkReadFailed =>
      'Couldn\'t mark the notification as read.';

  @override
  String get notificationDelete => 'Delete';

  @override
  String get notificationDeleteAction => 'Delete notification';

  @override
  String get notificationDeleteFailed =>
      'Couldn\'t delete the notification. Please try again.';

  @override
  String get notificationEmpty => 'No notifications yet.';

  @override
  String get notificationEmptyUnread => 'You\'re all caught up.';

  @override
  String get notificationFilterAll => 'All';

  @override
  String get notificationFilterUnread => 'Unread';

  @override
  String get notificationLoadFailed => 'Couldn\'t load notifications.';

  @override
  String get notificationLoadMoreFailed => 'Couldn\'t load more notifications.';

  @override
  String get notificationMarkAllRead => 'Mark all read';

  @override
  String get notificationMarkAllReadFailed =>
      'Couldn\'t mark all notifications as read.';

  @override
  String get notificationMarkReadFailed =>
      'Couldn\'t mark the notification as read.';

  @override
  String get notificationShowAll => 'View all notifications';

  @override
  String notificationTimeDateAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String notificationTimeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hrs ago',
      one: '$hours hr ago',
    );
    return '$_temp0';
  }

  @override
  String get notificationTimeJustNow => 'Just now';

  @override
  String notificationTimeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String notificationTimeYesterdayAt(String time) {
    return 'Yesterday, $time';
  }

  @override
  String get notificationTitle => 'Notifications';

  @override
  String get notificationUnreadLabel => 'Unread';

  @override
  String get onboardingFirstDescription =>
      'It doesn\'t have to be a great photo. Keep the one scene that stayed with you today, with no pressure.';

  @override
  String get onboardingFirstTitle => 'One photo from your day.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSecondDescription =>
      'Among scenes recorded by others, we connect you with one that\'s alike in composition, light, and mood.';

  @override
  String get onboardingSecondTitle => '7 days to find a similar view.';

  @override
  String get onboardingSecondWithinSevenDays => 'Within 7 days';

  @override
  String get onboardingSplashCaption =>
      'Two different days,\nalike for a moment.';

  @override
  String get onboardingSplashCheckFailed =>
      'We couldn\'t check your login.\nCheck your connection and try again.';

  @override
  String get onboardingSplashTagline =>
      'A coincidence that begins with one photo';

  @override
  String get onboardingStart => 'Start DALM';

  @override
  String get onboardingThirdDescription =>
      'Instead of live chat, you can quietly pass along a single thought on an anonymous postcard.';

  @override
  String get onboardingThirdPostcardSample =>
      'Beyond your scene today,\nmy day looked a bit different.';

  @override
  String get onboardingThirdTitle => 'A similar moment, a postcard.';

  @override
  String get photoAnalysisContinuesNote =>
      'The analysis of your photo continues even if you close the app.';

  @override
  String get photoAnalysisErrorEmptyResponse =>
      'The photo status response was empty.';

  @override
  String get photoAnalysisErrorInvalidData =>
      'The photo status response had data in an unexpected format.';

  @override
  String get photoAnalysisErrorNotReady =>
      'The photo analysis result isn\'t ready yet.';

  @override
  String get photoAnalysisErrorStatusCheckFailed =>
      'Couldn\'t check the photo\'s status.';

  @override
  String get photoAnalysisErrorUnsupportedStatus =>
      'This photo analysis status isn\'t supported.';

  @override
  String get photoAnalysisHeadline =>
      'Reading the light and composition in your photo.';

  @override
  String get photoAnalysisImageSemantics => 'Today\'s scene, being analyzed';

  @override
  String get photoAnalysisSlowNotice =>
      'This is taking a little longer than usual. You can wait on Home.';

  @override
  String get photoAnalysisStatusFailedBody =>
      'Your photo has already been received.\nThere\'s no need to upload it again.\nJust check its status.';

  @override
  String get photoAnalysisStatusFailedHeadline =>
      'We couldn\'t check your photo\'s status.';

  @override
  String get photoAnalysisStatusRecheck => 'Check again';

  @override
  String get photoAnalysisStatusTitle => 'Photo status';

  @override
  String get photoAnalysisStatusWaitingBody =>
      'You can check the result later\non the Today screen.';

  @override
  String get photoAnalysisStatusWaitingHeadline =>
      'We\'re still analyzing your photo.';

  @override
  String get photoAnalysisStepLightAndColor => 'Light';

  @override
  String get photoAnalysisStepSafety => 'Safety';

  @override
  String get photoAnalysisStepScene => 'Scene';

  @override
  String get photoAnalysisStepUpload => 'Upload';

  @override
  String get photoAnalysisSubtitle =>
      'Today\'s search will begin in just a moment.';

  @override
  String get photoAnalysisTitle => 'Reading the scene';

  @override
  String photoAnalysisUploadPercentSemantics(int percent) {
    return 'Uploading photo, $percent percent';
  }

  @override
  String photoAnalysisUploadRetrying(int attempt, int total) {
    return 'The connection is unstable. Sending again ($attempt/$total)';
  }

  @override
  String get photoAnalysisUploadingHeadline => 'Uploading your photo.';

  @override
  String photoAnalysisUploadingSubtitle(int percent) {
    return 'Uploading $percent% · We\'ll start reading the scene as soon as it\'s up.';
  }

  @override
  String get photoAnalysisWaitOnHome => 'Wait on Home';

  @override
  String get photoBackToTodayScreen => 'Back to Today';

  @override
  String get photoCameraPermissionAllow => 'Allow camera access';

  @override
  String get photoCameraPermissionDeny => 'Not now';

  @override
  String get photoCameraPermissionMessage =>
      'It\'s used to take today\'s photo, and the camera never runs without your permission.';

  @override
  String get photoCameraPermissionNote =>
      'You can change this anytime in Settings.';

  @override
  String get photoCameraPermissionTitle => 'Camera access is needed';

  @override
  String get photoCameraSettingsMessage =>
      'Camera permission is turned off. Turn it on in the app\'s settings to take photos.';

  @override
  String get photoCameraSettingsOpen => 'Open Settings';

  @override
  String get photoCameraSettingsTitle => 'Allow camera access in Settings';

  @override
  String get photoCropExportFailed =>
      'We couldn\'t save the edited photo to your device. Please check your storage and try again.';

  @override
  String get photoCropFixedRatio => 'Fixed ratio';

  @override
  String get photoCropHint => 'Pinch to zoom and drag to frame your scene.';

  @override
  String get photoCropNext => 'Next';

  @override
  String get photoCropReset => 'Reset';

  @override
  String get photoCropResetTooltip => 'Reset photo position';

  @override
  String get photoCropRotate => 'Rotate';

  @override
  String get photoCropRotateTooltip => 'Rotate photo 90 degrees';

  @override
  String get photoCropTitle => 'Adjust photo';

  @override
  String get photoCropUploading => 'Uploading your photo.';

  @override
  String get photoCropUploadingSemantics => 'Uploading photo';

  @override
  String get photoRecordHeadline => 'You kept today\'s scene.';

  @override
  String get photoRecordImageSemantics =>
      'The scene you kept as today\'s record';

  @override
  String get photoRecordSubtitle =>
      'Now take your time and wait for a similar perspective to arrive.';

  @override
  String get photoRecordViewMyMoment => 'See my moment in detail';

  @override
  String get photoRejectedBodyDefault =>
      'This photo didn\'t meet our guidelines.\nPlease choose another one.';

  @override
  String get photoRejectedBodyValidationFailed =>
      'Your photo was sent, but we couldn\'t finish checking it. In a moment, try uploading the same photo again from the Today screen.';

  @override
  String get photoRejectedDeleteFailed =>
      'We couldn\'t delete the photo. Please try again.';

  @override
  String get photoRejectedHeadline => 'We couldn\'t read the scene.';

  @override
  String get photoRejectedHeadlineValidationFailed =>
      'We couldn\'t check your photo.';

  @override
  String get photoRejectedImageNotUploaded => 'This photo wasn\'t uploaded.';

  @override
  String get photoRejectedImageSemantics =>
      'Today\'s scene, which didn\'t pass the check';

  @override
  String get photoRejectedLeaveForLater => 'I\'ll keep one later';

  @override
  String get photoRejectedNotStoredNote =>
      'Rejected photos and their AI analysis aren\'t stored on our servers.';

  @override
  String get photoRejectedRetryLater => 'Try again in a moment';

  @override
  String get photoRejectedTitle => 'Pick a different photo';

  @override
  String get photoRejectedTitleValidationFailed => 'Photo check error';

  @override
  String get photoRejectionReasonAdvertisement => 'Promotional image';

  @override
  String get photoRejectionReasonDuplicatePhoto => 'Duplicate photo';

  @override
  String get photoRejectionReasonQrOrBarcode => 'QR code/barcode';

  @override
  String get photoRejectionReasonScreenshot => 'Screenshot';

  @override
  String get photoRejectionReasonSensitiveInformation => 'Personal info';

  @override
  String get photoRejectionReasonSexualOrViolent => 'Inappropriate';

  @override
  String get photoRejectionReasonTextDominant => 'Mostly text';

  @override
  String get photoRejectionReasonTooBlurry => 'Too blurry';

  @override
  String get photoRejectionReasonTooDark => 'Not enough light';

  @override
  String get photoRejectionReasonValidationFailed => 'Temporary error';

  @override
  String get photoRejectionReasonsLabel => 'Hard to read';

  @override
  String photoSearchCompareNote(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your photo is compared with photos uploaded within $days days.',
      one: 'Your photo is compared with photos uploaded within $days day.',
    );
    return '$_temp0';
  }

  @override
  String photoSearchDayProgress(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String photoSearchDaysLater(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'In $days day',
    );
    return '$_temp0';
  }

  @override
  String get photoSearchStartTitle => 'Your search begins';

  @override
  String photoSearchTimelineSemantics(int total, int day) {
    return 'Day $day of the $total-day search';
  }

  @override
  String get photoUploadAlbumDescription => 'Pick one of your recent photos.';

  @override
  String get photoUploadAlbumOpenFailed =>
      'We couldn\'t open your album. Please try again in a moment.';

  @override
  String get photoUploadAlbumTitle => 'Choose from album';

  @override
  String get photoUploadCameraDescription =>
      'Capture the scene in front of you.';

  @override
  String get photoUploadCameraOpenFailed =>
      'We couldn\'t open the camera. Please try again in a moment.';

  @override
  String get photoUploadCameraPermissionCheckFailed =>
      'We couldn\'t check the camera permission. Please try again in a moment.';

  @override
  String get photoUploadCameraPermissionRestricted =>
      'Camera permission can\'t be changed on this device.';

  @override
  String get photoUploadCameraTitle => 'Take a photo';

  @override
  String get photoUploadErrorRegisterFailed => 'Couldn\'t upload the photo.';

  @override
  String get photoUploadFailureBadCertificate =>
      'We couldn\'t connect to the server securely. Please try again in a moment.';

  @override
  String get photoUploadFailureBadRequest =>
      'The server didn\'t accept the upload. Please choose the photo again.';

  @override
  String get photoUploadFailureCancelled => 'The photo upload was interrupted.';

  @override
  String get photoUploadFailureConflict =>
      'This photo can\'t be uploaded right now. Please check its status on the Today screen.';

  @override
  String get photoUploadFailureConnection =>
      'We couldn\'t reach the server. Please check your Wi-Fi or mobile data connection.';

  @override
  String get photoUploadFailureConnectionTimeout =>
      'The connection to the server timed out. Please check your internet connection and try again in a moment.';

  @override
  String get photoUploadFailureContentTypeMismatch =>
      'The file\'s contents don\'t match its photo format. Please choose another photo.';

  @override
  String get photoUploadFailureDuplicate =>
      'You\'ve already uploaded this photo. Please choose another one.';

  @override
  String photoUploadFailureFileSize(String size) {
    return 'Photo size $size';
  }

  @override
  String get photoUploadFailureFileUnreadable =>
      'We couldn\'t read the edited photo. Please choose the photo from your gallery again.';

  @override
  String get photoUploadFailureForbidden =>
      'This account can\'t upload photos.';

  @override
  String get photoUploadFailureHeadlineBlocked =>
      'This photo can\'t be uploaded';

  @override
  String get photoUploadFailureHeadlineRetry => 'Not sent yet';

  @override
  String get photoUploadFailureImageSemantics =>
      'Today\'s scene, which couldn\'t be uploaded';

  @override
  String get photoUploadFailureInvalidImage =>
      'This photo can\'t be opened. Please choose another one.';

  @override
  String get photoUploadFailureInvalidRatio =>
      'Please crop the photo to 4:5 again, then upload it.';

  @override
  String get photoUploadFailureLater => 'Later';

  @override
  String get photoUploadFailureOnboardingRequired =>
      'You can upload a photo once you finish signing up.';

  @override
  String get photoUploadFailureResolutionTooSmall =>
      'This photo\'s resolution is too low. Please choose a sharper original photo.';

  @override
  String get photoUploadFailureResponseTimeout =>
      'The server was slow to respond, so we couldn\'t confirm the upload. Your photo may already be uploaded.';

  @override
  String get photoUploadFailureRetryNote =>
      'When you try again, we\'ll first check whether today\'s photo was already uploaded.';

  @override
  String get photoUploadFailureRetryUnconfirmed =>
      'We tried again but couldn\'t confirm the upload.';

  @override
  String get photoUploadFailureSendTimeout =>
      'Sending the photo timed out. Please try again somewhere with a stable connection.';

  @override
  String get photoUploadFailureServerError =>
      'The server couldn\'t process the photo. Please try again in a moment.';

  @override
  String get photoUploadFailureTitle => 'Photo upload';

  @override
  String get photoUploadFailureTodayAlreadyExists =>
      'You\'ve already uploaded a photo today. You can see it on the Today screen.';

  @override
  String get photoUploadFailureTodayCheckFailed =>
      'We couldn\'t confirm whether today\'s photo was uploaded, so we didn\'t send it again. Please try again in a moment.';

  @override
  String get photoUploadFailureTooLarge =>
      'This photo is too large. Please choose a smaller one.';

  @override
  String get photoUploadFailureTooManyRequests =>
      'There are a lot of requests right now. Please wait a moment and try again.';

  @override
  String get photoUploadFailureTransformTimeout =>
      'Processing the server\'s response took too long, so we couldn\'t confirm whether the photo was uploaded.';

  @override
  String get photoUploadFailureUnauthorized =>
      'You need to log in. Please log in again, then upload your photo.';

  @override
  String get photoUploadFailureUnknown =>
      'We couldn\'t confirm the upload. Please try again in a moment.';

  @override
  String get photoUploadFailureUnsupportedFormat =>
      'This photo format isn\'t supported. Please choose a JPEG, PNG, or WEBP photo.';

  @override
  String get photoUploadLostPhotoRestoreFailed =>
      'We couldn\'t restore the photo you chose. Please choose it again.';

  @override
  String get photoUploadPlaceholderRatioNote =>
      'It\'s saved in a 4:5 portrait ratio.';

  @override
  String get photoUploadPlaceholderSemantics =>
      'Choose a photo from your album';

  @override
  String get photoUploadPlaceholderTitle => 'One photo';

  @override
  String get photoUploadPrivacyNote =>
      'Your photo isn\'t posted to a public feed.';

  @override
  String get photoUploadRecoveryLogin => 'Log in again';

  @override
  String get photoUploadRecoveryRetry => 'Try again';

  @override
  String postcardArchiveSectionReply(int count) {
    return 'Your turn to reply $count';
  }

  @override
  String postcardArchiveSectionWaiting(int count) {
    return 'Waiting for a reply $count';
  }

  @override
  String get postcardArchiveTitle => 'Postcards';

  @override
  String postcardArrivedFromScene(String title) {
    return 'A postcard has arrived\nfrom $title';
  }

  @override
  String postcardArrivedFromSender(String name) {
    return 'A postcard has arrived\nfrom $name';
  }

  @override
  String get postcardComposeHint =>
      'Write what you\'d like to share with them.';

  @override
  String get postcardComposePrivacyDetail =>
      'Once sent, it can\'t be edited or canceled.';

  @override
  String get postcardComposePrivacyTitle =>
      'Your name and photo details stay private.';

  @override
  String get postcardComposeTo => 'To a stranger';

  @override
  String get postcardDetailLoadFailed => 'We couldn\'t load the postcards.';

  @override
  String get postcardDetailManageTitle => 'Manage this postcard';

  @override
  String get postcardDetailNotFound => 'We couldn\'t find the postcard.';

  @override
  String get postcardDetailRecheckReply => 'Check again if you can reply';

  @override
  String get postcardDetailReport => 'Report this postcard';

  @override
  String get postcardDetailReportDescription =>
      'Choose a reason and submit your report.';

  @override
  String get postcardDetailRetryMarkRead => 'Try marking as read again';

  @override
  String get postcardDetailTitle => 'Exchanged postcards';

  @override
  String get postcardDetailViewMoment => 'View similar moment';

  @override
  String get postcardDetailWaiting => 'Waiting for their postcard.';

  @override
  String get postcardDetailWriteReply => 'Write a reply';

  @override
  String get postcardEmptyAction => 'Go to Moments';

  @override
  String get postcardEmptyDetail =>
      'When you find a similar moment, you can write a postcard to a stranger.';

  @override
  String get postcardEmptyTitle => 'No postcards\nexchanged yet';

  @override
  String get postcardEnvelopeOpen => 'Open';

  @override
  String get postcardLanguageEn => 'English';

  @override
  String get postcardLanguageJa => 'Japanese';

  @override
  String get postcardLanguageKo => 'Korean';

  @override
  String get postcardListInvalidNextPage =>
      'The next page of the postcard list is invalid.';

  @override
  String get postcardLoadEarlier => 'See earlier postcards';

  @override
  String get postcardLoadingMore => 'Loading postcards…';

  @override
  String postcardNewArrivalCaption(String date) {
    return 'New postcard · $date';
  }

  @override
  String get postcardNewBadge => 'New postcard';

  @override
  String get postcardOpenSealAction => 'Break the seal to open';

  @override
  String get postcardOpenSealHint => 'Tap the seal to open it.';

  @override
  String get postcardOriginal => 'Original';

  @override
  String get postcardQuietAction => 'Revisit past postcards';

  @override
  String postcardQuietReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count postcards are waiting for your reply.',
      one: '$count postcard is waiting for your reply.',
    );
    return '$_temp0';
  }

  @override
  String get postcardQuietTitle => 'No new postcards\nhave arrived';

  @override
  String get postcardQuietWaitingDetail =>
      'When a reply arrives, you can break the seal here.';

  @override
  String get postcardResponseEmpty => 'The postcard response is empty.';

  @override
  String get postcardResponseInvalidFormat =>
      'The postcard response has an unexpected format.';

  @override
  String get postcardRetryFailedLoad => 'Try loading postcards again';

  @override
  String get postcardSentDetail => 'Now it\'s their turn to write.';

  @override
  String get postcardSentTitle => 'Your postcard is on its way';

  @override
  String get postcardShowOriginal => 'See original';

  @override
  String get postcardShowTranslation => 'See translation';

  @override
  String postcardThreadPartnerName(String name) {
    return '$name';
  }

  @override
  String get postcardTranslated => 'Translated';

  @override
  String postcardTranslatedFrom(String language) {
    return 'Translated from $language';
  }

  @override
  String get postcardTranslating => 'Translating…';

  @override
  String get postcardTranslationRecheck => 'Check again';

  @override
  String get postcardTranslationFailed =>
      'We couldn\'t translate this, so here\'s the original.';

  @override
  String get postcardViewThread => 'View exchanged postcards';

  @override
  String get postcardViewThreadDescription =>
      'See every postcard you two have shared.';

  @override
  String get postcardWriteErrorAlreadySent =>
      'The postcard you sent earlier already arrived. This text wasn\'t sent, but we\'ve kept it for you.';

  @override
  String get postcardWriteErrorConflict =>
      'This postcard was already sent or is still being processed.';

  @override
  String get postcardWriteErrorContent => 'Please check what you wrote.';

  @override
  String get postcardWriteErrorForbidden =>
      'You can\'t send a postcard for this match.';

  @override
  String get postcardWriteErrorGeneric =>
      'Something went wrong while sending your postcard. Please try again.';

  @override
  String get postcardWriteErrorLength =>
      'Please write between 1 and 200 characters.';

  @override
  String get postcardWriteErrorMatchNotFound => 'We couldn\'t find this match.';

  @override
  String get postcardWriteSend => 'Send this postcard';

  @override
  String get postcardWriteSendShort => 'Send';

  @override
  String postcardWriteTranslationHint(String language) {
    return 'They\'ll read it translated into $language.';
  }

  @override
  String get postcardWriteViewSent => 'See sent postcard';

  @override
  String get profileAccountDelete => 'Delete account';

  @override
  String get profileAccountDeleteCaption =>
      'All your photos, matches, and postcards are permanently deleted and can\'t be recovered.';

  @override
  String get profileAccountDeleteConfirmMessage =>
      'All your photos, matches, and postcards will be permanently deleted and can\'t be recovered.';

  @override
  String get profileAccountDeleteConfirmTitle => 'Delete your account?';

  @override
  String get profileAccountDeleteFailed =>
      'Couldn\'t delete your account. Please try again.';

  @override
  String get profileAccountDeleting => 'Deleting account...';

  @override
  String get profileAccountLoggingOut => 'Logging out...';

  @override
  String get profileAccountLoginInfoLoadFailedRetry =>
      'Couldn\'t load your login info. Try again';

  @override
  String get profileAccountLoginInfoSection => 'Login info';

  @override
  String get profileAccountLogout => 'Log out';

  @override
  String get profileAccountLogoutConfirmMessage =>
      'You\'ll need to log in again to use DALM.';

  @override
  String get profileAccountLogoutConfirmTitle => 'Log out?';

  @override
  String get profileAccountLogoutFailed =>
      'Couldn\'t log out. Please try again.';

  @override
  String get profileAccountManageSection => 'Manage account';

  @override
  String get profileAccountTitle => 'Account';

  @override
  String get profileAppInfoContact => 'Contact us';

  @override
  String get profileAppInfoContactSubject => '[DALM inquiry]';

  @override
  String get profileAppInfoPrivacyPolicyOpenFailed =>
      'Couldn\'t open the Privacy Policy.';

  @override
  String get profileAppInfoTerms => 'Terms of Service';

  @override
  String get profileAppInfoTermsOpenFailed =>
      'Couldn\'t open the Terms of Service.';

  @override
  String get profileAppInfoTitle => 'App info';

  @override
  String profileAppInfoVersion(String version) {
    return 'Version $version';
  }

  @override
  String get profileAppInfoVersionFailed => 'Couldn\'t check the version.';

  @override
  String get profileAppInfoVersionLabel => 'App version';

  @override
  String get profileAppInfoVersionLoading => 'Checking version...';

  @override
  String profileCalendarDay(String month, int day) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0 $day';
  }

  @override
  String profileCalendarDayRecorded(String month, int day) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0 $day, recorded';
  }

  @override
  String profileCalendarRecordedDays(String month, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Recorded $days days in',
      one: 'Recorded $days day in',
    );
    String _temp1 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0 $_temp1';
  }

  @override
  String get profileCalendarReload => 'Reload calendar';

  @override
  String get profileCalendarTitle => 'Record calendar';

  @override
  String get profileErrorInvalidLoginProviderResponse =>
      'The login provider response was in an unexpected format.';

  @override
  String get profileErrorInvalidProfileResponse =>
      'The profile response was in an unexpected format.';

  @override
  String get profileErrorInvalidStats =>
      'The profile stats were in an unexpected format.';

  @override
  String get profileErrorLoginProviderLoadFailed =>
      'Couldn\'t load your login provider.';

  @override
  String get profileErrorProfileLoadFailed => 'Couldn\'t load your profile.';

  @override
  String get profileIdentityFallbackName => 'Me';

  @override
  String get profileIdentityLoadFailed => 'Couldn\'t load your profile.';

  @override
  String profileIdentityRecordingSince(int year, String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return 'Recording since $_temp0 $year';
  }

  @override
  String get profileLanguageServerNote =>
      'Some text from our server may still appear in Korean.';

  @override
  String get profileLanguageSystem => 'Use device language';

  @override
  String get profileLanguageSystemValue => 'Device';

  @override
  String get profileLanguageTitle => 'Language';

  @override
  String profileLifetimeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You\'ve recorded $count scenes in all.',
      one: 'You\'ve recorded $count scene in all.',
    );
    return '$_temp0';
  }

  @override
  String get profileLifetimeLoading => 'Loading your records.';

  @override
  String get profileLifetimeTitle => 'Your records so far';

  @override
  String get profileLifetimeViewMoments => 'View Moments';

  @override
  String get profileLoginAppleAccount => 'Apple account';

  @override
  String get profileLoginConnected => 'Connected';

  @override
  String get profileLoginEmailPrivate => 'Your email stays private.';

  @override
  String get profileLoginKakaoAccount => 'Kakao account';

  @override
  String get profileMonthCardEmptyHeadline => 'No scenes were recorded.';

  @override
  String get profileMonthCardPendingDetail =>
      'You\'ll see it once you have 3 photos this month.';

  @override
  String get profileMonthCardPendingHeadline =>
      'As your records grow,\nwe\'ll read your perspective.';

  @override
  String profileMonthCardPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String get profileMonthCardTooFewHeadline =>
      'Too few records\nto read your perspective.';

  @override
  String profileMonthCardTopDetail(int count, String label, int share) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0 · $label $share%';
  }

  @override
  String profileMonthCardTopHeadline(String label) {
    return 'You captured $label\nscenes most often.';
  }

  @override
  String profileMonthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get profileNotificationBlockedAllow => 'Allow notifications';

  @override
  String get profileNotificationBlockedMessage =>
      'Your phone isn\'t allowing notifications from DALM, so even the ones turned on below won\'t arrive.';

  @override
  String get profileNotificationBlockedOpenSettings => 'Open Settings';

  @override
  String get profileNotificationLoadFailedRetry =>
      'Couldn\'t load your notification settings. Try again';

  @override
  String get profileNotificationMatchDescription =>
      'We\'ll let you know when a new match is found.';

  @override
  String get profileNotificationMatchTitle => 'Parallel moment found';

  @override
  String get profileNotificationPostcardDescription =>
      'We\'ll let you know when an anonymous postcard arrives.';

  @override
  String get profileNotificationPostcardTitle => 'New postcard';

  @override
  String get profileNotificationSaveFailed =>
      'Couldn\'t save your notification settings. Please try again.';

  @override
  String get profileNotificationSearchExpiredDescription =>
      'We\'ll let you know whether a match was found and that your record has been kept.';

  @override
  String get profileNotificationSearchExpiredTitle => '7-day search ended';

  @override
  String get profileNotificationTimeQuietLabel => 'Quiet hours';

  @override
  String get profileNotificationTimeQuietValue => '11:00 PM–8:00 AM';

  @override
  String get profileNotificationTimeRecordLabel => 'Record reminder time';

  @override
  String get profileNotificationTimeRecordValue => '9:00 PM';

  @override
  String get profileNotificationTitle => 'Notification settings';

  @override
  String get profileNotificationValidationDescription =>
      'We\'ll let you know once your photo has been checked.';

  @override
  String get profileNotificationValidationTitle => 'Photo analysis results';

  @override
  String profilePhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String profilePhotoCountCompact(int count) {
    return '$count';
  }

  @override
  String get profilePrivacyDataUseDescription =>
      'Some data, processed so it can\'t identify you, may be used to improve the service.';

  @override
  String get profilePrivacyDataUseHelper =>
      'You can find the details in the Privacy Policy.';

  @override
  String get profilePrivacyDataUseTitle => 'Data used to improve the service';

  @override
  String get profilePrivacyExifDescription =>
      'We remove EXIF data, including date, device, and location, before sharing.';

  @override
  String get profilePrivacyExifHelper =>
      'The other person sees only your photo and an anonymous number.';

  @override
  String get profilePrivacyExifTitle => 'Photo details removed automatically';

  @override
  String get profilePrivacyMenuBlockedUsers => 'Blocked users';

  @override
  String get profilePrivacyMenuBlockedUsersCaption =>
      'View your block list and unblock people.';

  @override
  String get profilePrivacyMenuHiddenPostcards => 'Hidden postcards';

  @override
  String get profilePrivacyMenuHiddenPostcardsCaption =>
      'Show them again or delete them for good.';

  @override
  String get profilePrivacyMenuReports => 'Report history';

  @override
  String get profilePrivacyMenuReportsCaption =>
      'Check the status and outcome of your reports.';

  @override
  String get profilePrivacyTitle => 'Privacy and safety';

  @override
  String profileSceneAnalyzedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos analyzed',
      one: '$count photo analyzed',
    );
    return '$_temp0';
  }

  @override
  String get profileSceneCategoryMood => 'Mood';

  @override
  String get profileSceneCategoryObject => 'Objects';

  @override
  String get profileSceneCategoryScene => 'Scene';

  @override
  String profileSceneCellSemantics(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$label, $_temp0';
  }

  @override
  String get profileSceneEmpty => 'No image features have been analyzed yet.';

  @override
  String get profileSceneFootnote =>
      'These are the image features used for matching, gathered month by month.';

  @override
  String profileSceneLead(String label) {
    return 'Your most captured feature is $label';
  }

  @override
  String profileSceneLeadSemantics(String label, int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return 'Your most captured feature is $label, $_temp0, $percent% of analyzed photos';
  }

  @override
  String profileSceneLeadWithCategory(String label, String category) {
    return 'Your most captured feature is $label · $category';
  }

  @override
  String profileSceneShare(int percent) {
    return '$percent% of analyzed photos';
  }

  @override
  String get profileSceneTitle => 'Most captured scenes';

  @override
  String get profileStatsFoundMoments => 'Moments found';

  @override
  String get profileStatsReceivedPostcards => 'Postcards';

  @override
  String get profileStatsRecordedScenes => 'Scenes';

  @override
  String get profileTabTitle => 'Profile';

  @override
  String get profileTimeEmpty => 'No records';

  @override
  String profileTimeMostly(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'in the morning',
      'afternoon': 'in the afternoon',
      'evening': 'in the evening',
      'night': 'at night',
      'other': '',
    });
    return 'Mostly recorded $_temp0';
  }

  @override
  String profileTimePeakSemantics(int hour, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return 'Most frequent hour: $hour:00, $_temp0';
  }

  @override
  String profileTimePeakSentence(int from, int to, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You uploaded $count photos',
      one: 'You uploaded $count photo',
    );
    return '$_temp0 between $from:00 and $to:00.';
  }

  @override
  String profileTimePeriodLabel(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': 'Morning',
      'afternoon': 'Afternoon',
      'evening': 'Evening',
      'night': 'Night',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String profileTimePeriodRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get profileTimeTitle => 'Your usual hours';

  @override
  String get profileVisionHeadlineAnalyzing =>
      'We\'re still reading\nthis month\'s records.';

  @override
  String profileVisionHeadlinePastMonth(String month, int count) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return 'In $_temp0, $count moments\ncarry your own perspective.';
  }

  @override
  String profileVisionHeadlineThisMonth(int count) {
    return 'This month, $count moments\ncarry your own perspective.';
  }

  @override
  String profileVisionHeadlineTooFewPast(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return 'Too few records in $_temp0\nto read your perspective.';
  }

  @override
  String profileVisionHeroMeta(int year, String month, int count) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0 $year · $_temp1';
  }

  @override
  String get profileVisionLoadFailedRetry =>
      'Couldn\'t load the monthly perspective summary. Try again';

  @override
  String profileVisionStatsFoundValue(int count) {
    return '$count';
  }

  @override
  String get profileVisionStatsRecordedDaysLabel => 'Days recorded';

  @override
  String profileVisionStatsRecordedDaysValue(int count) {
    return '$count';
  }

  @override
  String get profileVisionStatsStreakLabel => 'Longest streak';

  @override
  String profileVisionStatsStreakValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String profileVisionTitleMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0 perspective';
  }

  @override
  String get profileVisionTitlePast => 'Past perspective';

  @override
  String get profileVisionTitleThisMonth => 'This month\'s perspective';

  @override
  String profileWeekdayMostOn(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '0': 'Sundays',
      '1': 'Mondays',
      '2': 'Tuesdays',
      '3': 'Wednesdays',
      '4': 'Thursdays',
      '5': 'Fridays',
      '6': 'Saturdays',
      'other': '',
    });
    return 'Mostly on $_temp0';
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
    return 'Photos by weekday: Sunday $sun, Monday $mon, Tuesday $tue, Wednesday $wed, Thursday $thu, Friday $fri, Saturday $sat';
  }

  @override
  String profileWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '0': 'Sun',
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get profileWeekdayTitle => 'Days you record most';

  @override
  String get safetyAnonymousUser => 'Anonymous user';

  @override
  String get safetyBlockDialogConfirm => 'Block';

  @override
  String get safetyBlockDialogMessage =>
      'Once blocked, your photos won\'t be matched with each other again, and the postcards you exchanged will be hidden from your screen.';

  @override
  String get safetyBlockDialogNoteUnblock =>
      'You can unblock them in Me › Privacy and safety › Blocked users.';

  @override
  String get safetyBlockDialogNoteUnknown =>
      'They won\'t know they\'ve been blocked.';

  @override
  String get safetyBlockDialogTitle => 'Block this person?';

  @override
  String get safetyBlockErrorAlreadyBlocked =>
      'You\'ve already blocked this user.';

  @override
  String get safetyBlockErrorCheckUser =>
      'Please check the user you\'re trying to block.';

  @override
  String get safetyBlockErrorGeneric => 'We couldn\'t block this user.';

  @override
  String get safetyBlockErrorNotAllowed => 'This user can\'t be blocked.';

  @override
  String get safetyBlockErrorNotFound => 'We couldn\'t find the user to block.';

  @override
  String safetyBlockedUserBlockedAt(String date) {
    return 'Blocked $date';
  }

  @override
  String get safetyBlockedUserUnblock => 'Unblock';

  @override
  String get safetyBlockedUsersDescription =>
      'Your photos won\'t be matched with blocked users, and you can\'t exchange postcards with them.';

  @override
  String get safetyBlockedUsersEmpty => 'You haven\'t blocked anyone.';

  @override
  String get safetyBlockedUsersErrorForbidden =>
      'You don\'t have permission to do this.';

  @override
  String get safetyBlockedUsersErrorGeneric =>
      'Something went wrong with your block list.';

  @override
  String get safetyBlockedUsersErrorNotFound => 'We couldn\'t find this user.';

  @override
  String get safetyBlockedUsersInfoDescription =>
      'You may be matched again from now on, but earlier photos and postcards aren\'t restored automatically.';

  @override
  String get safetyBlockedUsersInfoHelper =>
      'They won\'t be told that you unblocked them.';

  @override
  String get safetyBlockedUsersInfoTitle =>
      'What happens when you unblock someone?';

  @override
  String get safetyBlockedUsersTitle => 'Blocked users';

  @override
  String safetyDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get safetyHiddenErrorGeneric =>
      'Something went wrong with your hidden items. Please try again.';

  @override
  String get safetyHiddenErrorMomentPagesRepeated =>
      'The list of hidden moments returned the same page twice.';

  @override
  String get safetyHiddenErrorPostcardPagesRepeated =>
      'The list of hidden postcards returned the same page twice.';

  @override
  String get safetyHiddenItemsInfoDescription =>
      'Their photo and your shared result will appear in your Found list again.';

  @override
  String get safetyHiddenItemsInfoHelper =>
      'The other person won\'t get any notification.';

  @override
  String get safetyHiddenItemsInfoTitle =>
      'What happens when you show it again?';

  @override
  String get safetyHiddenItemsTitle => 'Hidden items';

  @override
  String get safetyHiddenMomentUntitled => 'Untitled moment';

  @override
  String get safetyHiddenMomentsDescription =>
      'Hidden moments don\'t appear in other lists, and you can bring them back anytime.';

  @override
  String get safetyHiddenMomentsEmpty => 'No hidden moments.';

  @override
  String get safetyHiddenPostcardDeleteNotice =>
      'To delete a postcard for good, show it again first, then use the delete menu.';

  @override
  String get safetyHiddenPostcardPhotoLabel => 'Photo of a hidden postcard';

  @override
  String get safetyHiddenPostcardsDescription =>
      'Hidden postcards don\'t appear in your Postcards tab, but they aren\'t deleted.';

  @override
  String get safetyHiddenPostcardsEmpty => 'No hidden postcards.';

  @override
  String get safetyHiddenRestore => 'Unhide';

  @override
  String safetyHiddenTabMoments(int count) {
    return 'Moments $count';
  }

  @override
  String safetyHiddenTabPostcards(int count) {
    return 'Postcards $count';
  }

  @override
  String get safetyInquiryCopyEmail => 'Copy email';

  @override
  String get safetyInquiryDescription =>
      'If you have questions about how your report is handled, please contact us.';

  @override
  String get safetyInquiryEmailAppUnavailable =>
      'Couldn\'t open an email app, so we copied the contact address.';

  @override
  String safetyInquiryEmailBody(String number) {
    return 'Report number: $number\n\nPlease write your inquiry here.';
  }

  @override
  String get safetyInquiryEmailCopied => 'Copied the contact email address.';

  @override
  String get safetyInquiryEmailLabel => 'Email';

  @override
  String get safetyInquiryEmailSubject =>
      '[DALM inquiry] Question about a report';

  @override
  String get safetyInquiryOpenEmailApp => 'Open email app';

  @override
  String get safetyInquiryReportNumberLabel => 'Report number';

  @override
  String get safetyReportCompleteBlockToo => 'Block this user too';

  @override
  String get safetyReportCompleteDescription =>
      'The photo is hidden right away. Our team will take a look.';

  @override
  String get safetyReportCompleteHeadline => 'Your report has been received.';

  @override
  String get safetyReportCompleteTitle => 'Report submitted';

  @override
  String get safetyReportDescriptionHint => 'Add more details (optional)';

  @override
  String get safetyReportDetailFooterBlocked =>
      'This person was blocked when you reported them.';

  @override
  String get safetyReportDetailFooterChecking =>
      'We\'re checking what was reported.';

  @override
  String get safetyReportDetailFooterHidden =>
      'It was hidden from your lists after you reported it.';

  @override
  String get safetyReportDetailNoViolationDescription =>
      'We didn\'t find a violation of our policies.';

  @override
  String get safetyReportDetailNoViolationTitle =>
      'We\'ve finished reviewing your report.';

  @override
  String get safetyReportDetailProcessSection => 'Progress';

  @override
  String get safetyReportDetailResolvedDescription =>
      'We confirmed that it violated our policies.';

  @override
  String get safetyReportDetailResolvedTitlePhoto =>
      'We\'ve taken action on the photo you reported.';

  @override
  String get safetyReportDetailResolvedTitlePostcard =>
      'We\'ve taken action on the postcard you reported.';

  @override
  String get safetyReportDetailResolvedTitleUnknown =>
      'We\'ve taken action on your report.';

  @override
  String get safetyReportDetailResolvedTitleUser =>
      'We\'ve taken action on the user you reported.';

  @override
  String get safetyReportDetailReviewingDescription =>
      'Our team is reviewing your report.';

  @override
  String get safetyReportDetailReviewingTitle =>
      'We\'re looking into your report.';

  @override
  String get safetyReportDetailStepCurrent => 'Current status';

  @override
  String get safetyReportDetailStepReceivedDescription =>
      'We received your report.';

  @override
  String get safetyReportDetailStepReceivedTitle => 'Report received';

  @override
  String get safetyReportDetailStepResolvedDescription =>
      'We\'ve taken the necessary action.';

  @override
  String get safetyReportDetailTargetSection => 'Reported item';

  @override
  String get safetyReportDetailTitle => 'Report details';

  @override
  String safetyReportDisplayId(String segment) {
    return 'Report $segment';
  }

  @override
  String get safetyReportErrorCheckContent =>
      'Please check the details of your report.';

  @override
  String get safetyReportErrorDetailTooLong =>
      'Please keep the extra details within 1,000 characters.';

  @override
  String get safetyReportErrorDuplicate =>
      'This report has already been submitted.';

  @override
  String get safetyReportErrorGeneric =>
      'Something went wrong while submitting your report. Please try again.';

  @override
  String get safetyReportErrorNotAllowed => 'This can\'t be reported.';

  @override
  String get safetyReportErrorNotFound =>
      'We couldn\'t find what you\'re reporting.';

  @override
  String get safetyReportFalseWarning =>
      'Repeated false reports may limit your use of the service.';

  @override
  String get safetyReportHelpContact => 'Contact us';

  @override
  String get safetyReportHelpTitle => 'Is anything else bothering you?';

  @override
  String get safetyReportHiddenUntilReviewed =>
      'Once reported, it stays hidden until the review is done.';

  @override
  String safetyReportHistoryCardSemantic(String reason, String status) {
    return '$reason, $status';
  }

  @override
  String get safetyReportHistoryDescription =>
      'Photos and postcards are hidden as soon as you report them, and we\'ll notify you of the outcome.';

  @override
  String get safetyReportHistoryEmpty => 'You haven\'t submitted any reports.';

  @override
  String get safetyReportHistoryErrorCheckInfo =>
      'Please check the report details.';

  @override
  String get safetyReportHistoryErrorForbidden =>
      'You don\'t have permission to view this report.';

  @override
  String get safetyReportHistoryErrorGeneric =>
      'Something went wrong while loading your reports.';

  @override
  String get safetyReportHistoryErrorNotFound =>
      'We couldn\'t find this report.';

  @override
  String get safetyReportHistoryHiddenLabel => 'Hidden';

  @override
  String safetyReportHistoryMeta(String id, String date) {
    return '$id · $date';
  }

  @override
  String get safetyReportHistoryTitle => 'Report history';

  @override
  String safetyReportPhotoOwner(String name) {
    return '$name\'s photo';
  }

  @override
  String get safetyReportPhotoSemantic => 'Photo being reported';

  @override
  String get safetyReportProcessingTimeDefault => 'Up to 24 hours';

  @override
  String get safetyReportQuestion => 'What went wrong?';

  @override
  String get safetyReportQuestionHint =>
      'Please choose the one reason that fits best.';

  @override
  String get safetyReportReasonAdvertisement => 'Ads or outside contact';

  @override
  String get safetyReportReasonHateOrDiscrimination => 'Hate or discrimination';

  @override
  String get safetyReportReasonImpersonation => 'Stolen photo';

  @override
  String get safetyReportReasonInappropriatePhoto => 'Inappropriate photo';

  @override
  String get safetyReportReasonOffensivePostcard => 'Inappropriate postcard';

  @override
  String get safetyReportReasonOther => 'Other';

  @override
  String get safetyReportReasonPersonalInformation => 'Exposed personal info';

  @override
  String get safetyReportReasonSexualOrViolent => 'Sexual or violent';

  @override
  String get safetyReportReasonUnknown => 'Checking the reason';

  @override
  String get safetyReportReporterPrivate =>
      'The other person won\'t see who reported them.';

  @override
  String get safetyReportResultEstimateLabel => 'Estimated time';

  @override
  String get safetyReportResultNotice =>
      'We\'ll notify you of the review outcome.';

  @override
  String get safetyReportResultNumberLabel => 'Reference number';

  @override
  String get safetyReportStatusNoViolation => 'No violation';

  @override
  String get safetyReportStatusResolved => 'Action taken';

  @override
  String get safetyReportStatusReviewing => 'In review';

  @override
  String get safetyReportSubmit => 'Submit report';

  @override
  String get safetyReportTargetPhoto => 'Reported photo';

  @override
  String get safetyReportTargetPostcard => 'Reported postcard';

  @override
  String get safetyReportTargetUnknown => 'Reported item';

  @override
  String get safetyReportTargetUser => 'Reported user';

  @override
  String get safetyReportTitlePhoto => 'Report photo';

  @override
  String get safetyReportTitlePostcard => 'Report postcard';

  @override
  String get safetyReportTitleUser => 'Report user';
}
