import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
  ];

  /// No description provided for @authLoginAccountRestricted.
  ///
  /// In ko, this message translates to:
  /// **'현재 이용이 제한된 계정이에요.'**
  String get authLoginAccountRestricted;

  /// No description provided for @authLoginAccountWithdrawn.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴 처리된 계정이에요.'**
  String get authLoginAccountWithdrawn;

  /// No description provided for @authLoginAgreeAndLogin.
  ///
  /// In ko, this message translates to:
  /// **'동의하고 로그인'**
  String get authLoginAgreeAndLogin;

  /// No description provided for @authLoginAppleAuthFailed.
  ///
  /// In ko, this message translates to:
  /// **'Apple 인증에 실패했어요. 다시 시도해주세요.'**
  String get authLoginAppleAuthFailed;

  /// No description provided for @authLoginAppleButton.
  ///
  /// In ko, this message translates to:
  /// **'Apple로 로그인'**
  String get authLoginAppleButton;

  /// No description provided for @authLoginAppleFailed.
  ///
  /// In ko, this message translates to:
  /// **'Apple 로그인에 실패했어요. 다시 시도해주세요.'**
  String get authLoginAppleFailed;

  /// No description provided for @authLoginAppleTemporarilyUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'Apple 로그인 연결이 원활하지 않아요. 잠시 후 다시 시도해주세요.'**
  String get authLoginAppleTemporarilyUnavailable;

  /// No description provided for @authLoginAppleUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'현재 Apple 로그인을 이용할 수 없어요.'**
  String get authLoginAppleUnavailable;

  /// No description provided for @authLoginConsentAge.
  ///
  /// In ko, this message translates to:
  /// **'[필수] 만 14세 이상이에요'**
  String get authLoginConsentAge;

  /// No description provided for @authLoginConsentGemini.
  ///
  /// In ko, this message translates to:
  /// **'[필수] 사진을 Google Gemini로 보내 AI 제목과 매칭 설명을 만드는 데 동의해요'**
  String get authLoginConsentGemini;

  /// No description provided for @authLoginConsentGeminiReference.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리방침 6~8장'**
  String get authLoginConsentGeminiReference;

  /// No description provided for @authLoginConsentPrivacy.
  ///
  /// In ko, this message translates to:
  /// **'[필수] 개인정보 처리방침에 따른 개인정보 수집·이용에 동의해요'**
  String get authLoginConsentPrivacy;

  /// No description provided for @authLoginConsentSentence.
  ///
  /// In ko, this message translates to:
  /// **'로그인 전에 DALM의 {terms} 및\n{privacy}를 확인해 주세요.'**
  String authLoginConsentSentence(String terms, String privacy);

  /// No description provided for @authLoginConsentSheetMessage.
  ///
  /// In ko, this message translates to:
  /// **'로그인 전에 이용약관과 개인정보 처리방침을 확인해 주세요.'**
  String get authLoginConsentSheetMessage;

  /// No description provided for @authLoginConsentSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'서비스 이용 동의'**
  String get authLoginConsentSheetTitle;

  /// No description provided for @authLoginConsentTerms.
  ///
  /// In ko, this message translates to:
  /// **'[필수] 서비스 이용약관에 동의해요'**
  String get authLoginConsentTerms;

  /// No description provided for @authLoginFailed.
  ///
  /// In ko, this message translates to:
  /// **'로그인에 실패했습니다.'**
  String get authLoginFailed;

  /// No description provided for @authLoginHeadline.
  ///
  /// In ko, this message translates to:
  /// **'당신의 하루가\n나란해질 준비를 해요.'**
  String get authLoginHeadline;

  /// No description provided for @authLoginInvalidResponse.
  ///
  /// In ko, this message translates to:
  /// **'로그인 응답 형식이 올바르지 않습니다.'**
  String get authLoginInvalidResponse;

  /// No description provided for @authLoginKakaoButton.
  ///
  /// In ko, this message translates to:
  /// **'카카오 로그인'**
  String get authLoginKakaoButton;

  /// No description provided for @authLoginKakaoFailed.
  ///
  /// In ko, this message translates to:
  /// **'카카오 로그인에 실패했어요. 다시 시도해주세요.'**
  String get authLoginKakaoFailed;

  /// No description provided for @authLoginLinkOpenFailed.
  ///
  /// In ko, this message translates to:
  /// **'페이지를 열지 못했습니다.'**
  String get authLoginLinkOpenFailed;

  /// No description provided for @authLoginOpenLink.
  ///
  /// In ko, this message translates to:
  /// **'{label} 열기'**
  String authLoginOpenLink(String label);

  /// No description provided for @authLoginPhotoLabelWithinSevenDays.
  ///
  /// In ko, this message translates to:
  /// **'7일 안에'**
  String get authLoginPhotoLabelWithinSevenDays;

  /// No description provided for @authLoginTermsOfService.
  ///
  /// In ko, this message translates to:
  /// **'서비스 이용약관'**
  String get authLoginTermsOfService;

  /// No description provided for @authSessionExpired.
  ///
  /// In ko, this message translates to:
  /// **'로그인이 만료됐어요. 다시 로그인해 주세요.'**
  String get authSessionExpired;

  /// No description provided for @commonBack.
  ///
  /// In ko, this message translates to:
  /// **'뒤로 가기'**
  String get commonBack;

  /// No description provided for @commonBackToMoments.
  ///
  /// In ko, this message translates to:
  /// **'순간들로 돌아가기'**
  String get commonBackToMoments;

  /// No description provided for @commonCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// No description provided for @commonChooseAnotherPhoto.
  ///
  /// In ko, this message translates to:
  /// **'다른 사진 선택하기'**
  String get commonChooseAnotherPhoto;

  /// No description provided for @commonClose.
  ///
  /// In ko, this message translates to:
  /// **'닫기'**
  String get commonClose;

  /// No description provided for @commonComposition.
  ///
  /// In ko, this message translates to:
  /// **'구도'**
  String get commonComposition;

  /// No description provided for @commonConfirm.
  ///
  /// In ko, this message translates to:
  /// **'확인'**
  String get commonConfirm;

  /// No description provided for @commonDaysLeft.
  ///
  /// In ko, this message translates to:
  /// **'{days}일 남음'**
  String commonDaysLeft(int days);

  /// No description provided for @commonEmptyServerResponse.
  ///
  /// In ko, this message translates to:
  /// **'서버 응답이 비어 있습니다.'**
  String get commonEmptyServerResponse;

  /// No description provided for @commonFoundMoment.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간을 발견했어요.'**
  String get commonFoundMoment;

  /// No description provided for @commonInvalidServerData.
  ///
  /// In ko, this message translates to:
  /// **'서버 응답의 data 형식이 올바르지 않습니다.'**
  String get commonInvalidServerData;

  /// No description provided for @commonMore.
  ///
  /// In ko, this message translates to:
  /// **'더보기'**
  String get commonMore;

  /// No description provided for @commonMyScene.
  ///
  /// In ko, this message translates to:
  /// **'나의 장면'**
  String get commonMyScene;

  /// No description provided for @commonPhotoCheckFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 확인하지 못했어요'**
  String get commonPhotoCheckFailed;

  /// No description provided for @commonPhotoLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 불러오지 못했습니다'**
  String get commonPhotoLoadFailed;

  /// No description provided for @commonPrivacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리방침'**
  String get commonPrivacyPolicy;

  /// No description provided for @commonReceivedPostcard.
  ///
  /// In ko, this message translates to:
  /// **'받은 엽서'**
  String get commonReceivedPostcard;

  /// No description provided for @commonRefreshFailed.
  ///
  /// In ko, this message translates to:
  /// **'새로 불러오지 못했어요.'**
  String get commonRefreshFailed;

  /// No description provided for @commonReportAlsoBlocks.
  ///
  /// In ko, this message translates to:
  /// **'신고가 접수되면 상대도 함께 차단돼요.'**
  String get commonReportAlsoBlocks;

  /// No description provided for @commonRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get commonRetry;

  /// No description provided for @commonSearching.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중'**
  String get commonSearching;

  /// No description provided for @commonSearchingForMoment.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간을 찾고 있어요.'**
  String get commonSearchingForMoment;

  /// No description provided for @commonSeeAll.
  ///
  /// In ko, this message translates to:
  /// **'모두 보기'**
  String get commonSeeAll;

  /// No description provided for @commonSelected.
  ///
  /// In ko, this message translates to:
  /// **'선택됨'**
  String get commonSelected;

  /// No description provided for @commonSentPostcard.
  ///
  /// In ko, this message translates to:
  /// **'보낸 엽서'**
  String get commonSentPostcard;

  /// No description provided for @commonStrangerScene.
  ///
  /// In ko, this message translates to:
  /// **'낯선 이의 장면'**
  String get commonStrangerScene;

  /// No description provided for @commonToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘'**
  String get commonToday;

  /// No description provided for @commonTodaysPhoto.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 사진'**
  String get commonTodaysPhoto;

  /// No description provided for @commonTodaysRecord.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 기록'**
  String get commonTodaysRecord;

  /// No description provided for @commonWritePostcard.
  ///
  /// In ko, this message translates to:
  /// **'엽서 쓰기'**
  String get commonWritePostcard;

  /// No description provided for @coreAppBarNotifications.
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get coreAppBarNotifications;

  /// No description provided for @coreAuthAccessTokenReadFailed.
  ///
  /// In ko, this message translates to:
  /// **'Access Token을 읽지 못했습니다.'**
  String get coreAuthAccessTokenReadFailed;

  /// No description provided for @coreAuthRefreshTokenMissing.
  ///
  /// In ko, this message translates to:
  /// **'저장된 Refresh Token이 없습니다.'**
  String get coreAuthRefreshTokenMissing;

  /// No description provided for @coreAuthTokenRefreshEmptyResponse.
  ///
  /// In ko, this message translates to:
  /// **'토큰 재발급 응답이 비어 있습니다.'**
  String get coreAuthTokenRefreshEmptyResponse;

  /// No description provided for @coreAuthTokenRefreshFailed.
  ///
  /// In ko, this message translates to:
  /// **'토큰 재발급에 실패했습니다.'**
  String get coreAuthTokenRefreshFailed;

  /// No description provided for @coreAuthTokenRefreshInvalidData.
  ///
  /// In ko, this message translates to:
  /// **'토큰 재발급 응답의 data 형식이 올바르지 않습니다.'**
  String get coreAuthTokenRefreshInvalidData;

  /// No description provided for @coreBootstrapFailed.
  ///
  /// In ko, this message translates to:
  /// **'앱 환경을 준비하지 못했어요.'**
  String get coreBootstrapFailed;

  /// No description provided for @coreLoading.
  ///
  /// In ko, this message translates to:
  /// **'로딩 중'**
  String get coreLoading;

  /// No description provided for @coreLoadingContent.
  ///
  /// In ko, this message translates to:
  /// **'불러오는 중'**
  String get coreLoadingContent;

  /// No description provided for @coreNavMe.
  ///
  /// In ko, this message translates to:
  /// **'나'**
  String get coreNavMe;

  /// No description provided for @coreNavMoments.
  ///
  /// In ko, this message translates to:
  /// **'순간들'**
  String get coreNavMoments;

  /// No description provided for @coreNavPostcards.
  ///
  /// In ko, this message translates to:
  /// **'엽서함'**
  String get coreNavPostcards;

  /// No description provided for @coreNetworkBadCertificate.
  ///
  /// In ko, this message translates to:
  /// **'서버의 보안 인증서를 확인할 수 없습니다.'**
  String get coreNetworkBadCertificate;

  /// No description provided for @coreNetworkCancelled.
  ///
  /// In ko, this message translates to:
  /// **'요청이 취소되었습니다.'**
  String get coreNetworkCancelled;

  /// No description provided for @coreNetworkConnectionError.
  ///
  /// In ko, this message translates to:
  /// **'네트워크 연결을 확인해주세요.'**
  String get coreNetworkConnectionError;

  /// No description provided for @coreNetworkConnectionTimeout.
  ///
  /// In ko, this message translates to:
  /// **'서버 연결 시간이 초과되었습니다.'**
  String get coreNetworkConnectionTimeout;

  /// No description provided for @coreNetworkReceiveTimeout.
  ///
  /// In ko, this message translates to:
  /// **'서버 응답 시간이 초과되었습니다.'**
  String get coreNetworkReceiveTimeout;

  /// No description provided for @coreNetworkRequestFailed.
  ///
  /// In ko, this message translates to:
  /// **'서버 요청에 실패했습니다.'**
  String get coreNetworkRequestFailed;

  /// No description provided for @coreNetworkSendTimeout.
  ///
  /// In ko, this message translates to:
  /// **'요청 전송 시간이 초과되었습니다.'**
  String get coreNetworkSendTimeout;

  /// No description provided for @coreNetworkTransformTimeout.
  ///
  /// In ko, this message translates to:
  /// **'응답 데이터 처리 시간이 초과되었습니다.'**
  String get coreNetworkTransformTimeout;

  /// No description provided for @coreNetworkUnknownError.
  ///
  /// In ko, this message translates to:
  /// **'알 수 없는 오류가 발생했습니다.'**
  String get coreNetworkUnknownError;

  /// No description provided for @corePhotoLoading.
  ///
  /// In ko, this message translates to:
  /// **'사진 로딩 중'**
  String get corePhotoLoading;

  /// No description provided for @corePhotoPairHiddenLabel.
  ///
  /// In ko, this message translates to:
  /// **'아직 가려진\n낯선 사람의 장면'**
  String get corePhotoPairHiddenLabel;

  /// No description provided for @coreProgressDayLabel.
  ///
  /// In ko, this message translates to:
  /// **'{day}일째'**
  String coreProgressDayLabel(int day);

  /// No description provided for @coreProgressDayLabelEnded.
  ///
  /// In ko, this message translates to:
  /// **'{day}일째 · 종료'**
  String coreProgressDayLabelEnded(int day);

  /// No description provided for @dateDaysAgo.
  ///
  /// In ko, this message translates to:
  /// **'{days}일 전'**
  String dateDaysAgo(int days);

  /// No description provided for @dateMonthDay.
  ///
  /// In ko, this message translates to:
  /// **'{month}월 {day}일'**
  String dateMonthDay(String month, int day);

  /// No description provided for @dateYearMonth.
  ///
  /// In ko, this message translates to:
  /// **'{year}년 {month}월'**
  String dateYearMonth(int year, String month);

  /// No description provided for @dateYearMonthDay.
  ///
  /// In ko, this message translates to:
  /// **'{year}년 {month}월 {day}일'**
  String dateYearMonthDay(int year, String month, int day);

  /// No description provided for @dateYesterday.
  ///
  /// In ko, this message translates to:
  /// **'어제'**
  String get dateYesterday;

  /// No description provided for @homeAccordionHintDetail.
  ///
  /// In ko, this message translates to:
  /// **'상세 보기'**
  String get homeAccordionHintDetail;

  /// No description provided for @homeAccordionHintEnlarge.
  ///
  /// In ko, this message translates to:
  /// **'크게 보기'**
  String get homeAccordionHintEnlarge;

  /// No description provided for @homeAccordionHintExpand.
  ///
  /// In ko, this message translates to:
  /// **'펼치기'**
  String get homeAccordionHintExpand;

  /// No description provided for @homeDataLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'홈 데이터를 불러오지 못했습니다.'**
  String get homeDataLoadFailed;

  /// No description provided for @homeEmptySearchingBody.
  ///
  /// In ko, this message translates to:
  /// **'사진을 남기면 닮은 장면을 7일 동안 찾아요.'**
  String get homeEmptySearchingBody;

  /// No description provided for @homeEmptySearchingTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 찾고 있는 닮은 순간이 없어요.'**
  String get homeEmptySearchingTitle;

  /// No description provided for @homeLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'홈 데이터를 불러오지 못했어요.'**
  String get homeLoadFailed;

  /// No description provided for @homeMomentStamp.
  ///
  /// In ko, this message translates to:
  /// **'{date}  ·  {day}일째'**
  String homeMomentStamp(String date, int day);

  /// No description provided for @homeNotificationsTooltip.
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get homeNotificationsTooltip;

  /// No description provided for @homeNotificationsUnreadTooltip.
  ///
  /// In ko, this message translates to:
  /// **'읽지 않은 알림'**
  String get homeNotificationsUnreadTooltip;

  /// No description provided for @homeOpenSimilarMoment.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간 열기'**
  String get homeOpenSimilarMoment;

  /// No description provided for @homeRecentMatchFoundStamp.
  ///
  /// In ko, this message translates to:
  /// **'{when} · 닮은 순간 발견'**
  String homeRecentMatchFoundStamp(String when);

  /// No description provided for @homeRecentMatchNewCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}개의 새로운 발견'**
  String homeRecentMatchNewCount(int count);

  /// No description provided for @homeRecentMatchSectionLabel.
  ///
  /// In ko, this message translates to:
  /// **'최근 매칭'**
  String get homeRecentMatchSectionLabel;

  /// No description provided for @homeRecentMatchSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{title}, 닮은 순간 열기'**
  String homeRecentMatchSemantics(String title);

  /// No description provided for @homeSearchingCardDaySemantics.
  ///
  /// In ko, this message translates to:
  /// **'탐색 {day}일 차'**
  String homeSearchingCardDaySemantics(int day);

  /// No description provided for @homeSearchingMomentsTitle.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중인 순간'**
  String get homeSearchingMomentsTitle;

  /// No description provided for @homeSearchingSectionCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}개'**
  String homeSearchingSectionCount(int count);

  /// No description provided for @homeSearchingSectionTitle.
  ///
  /// In ko, this message translates to:
  /// **'평행한 순간을 찾는 중'**
  String get homeSearchingSectionTitle;

  /// No description provided for @homeSectionLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'불러오지 못했어요.'**
  String get homeSectionLoadFailed;

  /// No description provided for @homeTodayAnalyzing.
  ///
  /// In ko, this message translates to:
  /// **'사진 분석 중'**
  String get homeTodayAnalyzing;

  /// No description provided for @homeTodayCannotRegister.
  ///
  /// In ko, this message translates to:
  /// **'지금은 사진을 등록할 수 없어요.'**
  String get homeTodayCannotRegister;

  /// No description provided for @homeTodayChooseAnother.
  ///
  /// In ko, this message translates to:
  /// **'다른 사진을 선택해 주세요.'**
  String get homeTodayChooseAnother;

  /// No description provided for @homeTodayLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 사진을 불러오지 못했어요.'**
  String get homeTodayLoadFailed;

  /// No description provided for @homeTodayMatchedTitle.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간을 발견했어요'**
  String get homeTodayMatchedTitle;

  /// No description provided for @homeTodayPrompt.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 어떤 장면을\n남기고 싶나요?'**
  String get homeTodayPrompt;

  /// No description provided for @homeTodayRejectedTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 장면은 남기기 어려워요'**
  String get homeTodayRejectedTitle;

  /// No description provided for @homeTodayRetryLater.
  ///
  /// In ko, this message translates to:
  /// **'잠시 후 다시 등록해 주세요.'**
  String get homeTodayRetryLater;

  /// No description provided for @homeTodayReupload.
  ///
  /// In ko, this message translates to:
  /// **'사진 다시 등록하기'**
  String get homeTodayReupload;

  /// No description provided for @homeTodaySearchingTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 장면을 남겼어요'**
  String get homeTodaySearchingTitle;

  /// No description provided for @homeTodayStamp.
  ///
  /// In ko, this message translates to:
  /// **'오늘  ·  {date}'**
  String homeTodayStamp(String date);

  /// No description provided for @homeTodayUpload.
  ///
  /// In ko, this message translates to:
  /// **'오늘 사진 올리기'**
  String get homeTodayUpload;

  /// No description provided for @homeTodayUploadFailedTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진을 보내지 못했어요'**
  String get homeTodayUploadFailedTitle;

  /// No description provided for @homeTodayUploadRetrying.
  ///
  /// In ko, this message translates to:
  /// **'연결이 불안정해 다시 보내는 중'**
  String get homeTodayUploadRetrying;

  /// No description provided for @homeTodayUploading.
  ///
  /// In ko, this message translates to:
  /// **'올리는 중 {percent}%'**
  String homeTodayUploading(int percent);

  /// No description provided for @homeTodayUploadingTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 장면을 올리고 있어요'**
  String get homeTodayUploadingTitle;

  /// No description provided for @homeTodayValidatingTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 장면을 살펴보고 있어요'**
  String get homeTodayValidatingTitle;

  /// No description provided for @homeTodayWhySimilar.
  ///
  /// In ko, this message translates to:
  /// **'두 사진이 닮은 이유'**
  String get homeTodayWhySimilar;

  /// No description provided for @matchDetailExplanationUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'매칭 이유를 아직 확인할 수 없어요.'**
  String get matchDetailExplanationUnavailable;

  /// No description provided for @matchDetailFoundOn.
  ///
  /// In ko, this message translates to:
  /// **'발견 · {date}'**
  String matchDetailFoundOn(String date);

  /// No description provided for @matchDetailHeadline.
  ///
  /// In ko, this message translates to:
  /// **'서로 다른 곳에서,\n비슷한 순간을 보았어요'**
  String get matchDetailHeadline;

  /// No description provided for @matchDetailInvalidData.
  ///
  /// In ko, this message translates to:
  /// **'매칭 상세 응답의 data 형식이 올바르지 않습니다.'**
  String get matchDetailInvalidData;

  /// No description provided for @matchDetailLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간을 불러오지 못했어요.'**
  String get matchDetailLoadFailed;

  /// No description provided for @matchDetailRatePrompt.
  ///
  /// In ko, this message translates to:
  /// **'두 장면이 닮아 보이나요?'**
  String get matchDetailRatePrompt;

  /// No description provided for @matchDetailSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 닮은 순간'**
  String get matchDetailSheetTitle;

  /// No description provided for @matchDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간'**
  String get matchDetailTitle;

  /// No description provided for @matchDetailUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'매칭 상세 정보를 아직 확인할 수 없어요.'**
  String get matchDetailUnavailable;

  /// No description provided for @matchEvaluationAnonymousUser.
  ///
  /// In ko, this message translates to:
  /// **'익명 사용자'**
  String get matchEvaluationAnonymousUser;

  /// No description provided for @matchEvaluationHideFailed.
  ///
  /// In ko, this message translates to:
  /// **'이 순간을 숨기지 못했어요. 다시 시도해주세요.'**
  String get matchEvaluationHideFailed;

  /// No description provided for @matchEvaluationLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'매칭 정보를 불러오지 못했어요.'**
  String get matchEvaluationLoadFailed;

  /// No description provided for @matchEvaluationOptionNotSimilarDescription.
  ///
  /// In ko, this message translates to:
  /// **'다음에는 이런 결과를 피하고 싶어요.'**
  String get matchEvaluationOptionNotSimilarDescription;

  /// No description provided for @matchEvaluationOptionNotSimilarTitle.
  ///
  /// In ko, this message translates to:
  /// **'전혀 닮지 않았어요'**
  String get matchEvaluationOptionNotSimilarTitle;

  /// No description provided for @matchEvaluationOptionSomewhatSimilarDescription.
  ///
  /// In ko, this message translates to:
  /// **'일부 특징은 비슷하게 느껴져요.'**
  String get matchEvaluationOptionSomewhatSimilarDescription;

  /// No description provided for @matchEvaluationOptionSomewhatSimilarTitle.
  ///
  /// In ko, this message translates to:
  /// **'조금 닮았어요'**
  String get matchEvaluationOptionSomewhatSimilarTitle;

  /// No description provided for @matchEvaluationOptionUnsureDescription.
  ///
  /// In ko, this message translates to:
  /// **'닮은 점을 판단하기 어려워요.'**
  String get matchEvaluationOptionUnsureDescription;

  /// No description provided for @matchEvaluationOptionUnsureTitle.
  ///
  /// In ko, this message translates to:
  /// **'잘 모르겠어요'**
  String get matchEvaluationOptionUnsureTitle;

  /// No description provided for @matchEvaluationOptionVerySimilarDescription.
  ///
  /// In ko, this message translates to:
  /// **'빛·구도·분위기가 모두 닮았어요.'**
  String get matchEvaluationOptionVerySimilarDescription;

  /// No description provided for @matchEvaluationOptionVerySimilarTitle.
  ///
  /// In ko, this message translates to:
  /// **'정말 닮았어요'**
  String get matchEvaluationOptionVerySimilarTitle;

  /// No description provided for @matchEvaluationPrivateNotice.
  ///
  /// In ko, this message translates to:
  /// **'상대방에게는 평가 내용이 공개되지 않아요.'**
  String get matchEvaluationPrivateNotice;

  /// No description provided for @matchEvaluationPurpose.
  ///
  /// In ko, this message translates to:
  /// **'평가는 다음 매칭을 더 잘 찾는 데 사용돼요.'**
  String get matchEvaluationPurpose;

  /// No description provided for @matchEvaluationQuestion.
  ///
  /// In ko, this message translates to:
  /// **'두 장면이 얼마나 닮았나요?'**
  String get matchEvaluationQuestion;

  /// No description provided for @matchEvaluationSaveFailed.
  ///
  /// In ko, this message translates to:
  /// **'평가를 저장하지 못했어요. 다시 시도해주세요.'**
  String get matchEvaluationSaveFailed;

  /// No description provided for @matchEvaluationSaved.
  ///
  /// In ko, this message translates to:
  /// **'평가를 보냈어요.'**
  String get matchEvaluationSaved;

  /// No description provided for @matchEvaluationSubmit.
  ///
  /// In ko, this message translates to:
  /// **'평가 보내기'**
  String get matchEvaluationSubmit;

  /// No description provided for @matchEvaluationSubmitting.
  ///
  /// In ko, this message translates to:
  /// **'평가 보내는 중...'**
  String get matchEvaluationSubmitting;

  /// No description provided for @matchEvaluationTitle.
  ///
  /// In ko, this message translates to:
  /// **'매칭 평가'**
  String get matchEvaluationTitle;

  /// No description provided for @matchManagementBlock.
  ///
  /// In ko, this message translates to:
  /// **'익명 사용자 차단'**
  String get matchManagementBlock;

  /// No description provided for @matchManagementBlockDescription.
  ///
  /// In ko, this message translates to:
  /// **'서로의 사진이 다시 매칭되지 않아요.'**
  String get matchManagementBlockDescription;

  /// No description provided for @matchManagementHide.
  ///
  /// In ko, this message translates to:
  /// **'이 순간 숨기기'**
  String get matchManagementHide;

  /// No description provided for @matchManagementHideDescription.
  ///
  /// In ko, this message translates to:
  /// **'목록에서 숨기며 언제든 다시 표시할 수 있어요.'**
  String get matchManagementHideDescription;

  /// No description provided for @matchManagementRate.
  ///
  /// In ko, this message translates to:
  /// **'닮은 정도 평가하기'**
  String get matchManagementRate;

  /// No description provided for @matchManagementReportPhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 신고하기'**
  String get matchManagementReportPhoto;

  /// No description provided for @matchManagementReportPhotoDescription.
  ///
  /// In ko, this message translates to:
  /// **'문제되는 사진과 신고 사유를 확인해요.'**
  String get matchManagementReportPhotoDescription;

  /// No description provided for @matchNotFound.
  ///
  /// In ko, this message translates to:
  /// **'매칭을 찾지 못했어요.'**
  String get matchNotFound;

  /// No description provided for @matchPhotoInfoInvalid.
  ///
  /// In ko, this message translates to:
  /// **'매칭 사진 정보가 올바르지 않습니다.'**
  String get matchPhotoInfoInvalid;

  /// No description provided for @matchPostcardBlocked.
  ///
  /// In ko, this message translates to:
  /// **'지금은 엽서를 보낼 수 없어요'**
  String get matchPostcardBlocked;

  /// No description provided for @matchPostcardWaitingFirstDescription.
  ///
  /// In ko, this message translates to:
  /// **'사진을 먼저 남긴 상대가 엽서를 건넬 차례예요.'**
  String get matchPostcardWaitingFirstDescription;

  /// No description provided for @matchPostcardWaitingFirstTitle.
  ///
  /// In ko, this message translates to:
  /// **'상대의 첫 엽서를 기다리고 있어요'**
  String get matchPostcardWaitingFirstTitle;

  /// No description provided for @matchPostcardWaitingReplyDescription.
  ///
  /// In ko, this message translates to:
  /// **'엽서를 건넸어요. 다음 엽서는 상대가 보낼 차례예요.'**
  String get matchPostcardWaitingReplyDescription;

  /// No description provided for @matchPostcardWaitingReplyTitle.
  ///
  /// In ko, this message translates to:
  /// **'상대의 답장을 기다리고 있어요'**
  String get matchPostcardWaitingReplyTitle;

  /// No description provided for @matchPostcardYourTurn.
  ///
  /// In ko, this message translates to:
  /// **'엽서 한 장을 건넬 차례예요.'**
  String get matchPostcardYourTurn;

  /// No description provided for @matchReportUser.
  ///
  /// In ko, this message translates to:
  /// **'사용자 신고'**
  String get matchReportUser;

  /// No description provided for @matchRevealHeadline.
  ///
  /// In ko, this message translates to:
  /// **'하루에 닮은 순간을 찾았어요.'**
  String get matchRevealHeadline;

  /// No description provided for @matchRevealOpen.
  ///
  /// In ko, this message translates to:
  /// **'두 장면이 닮은 이유 보기'**
  String get matchRevealOpen;

  /// No description provided for @matchSimilarityColor.
  ///
  /// In ko, this message translates to:
  /// **'색감'**
  String get matchSimilarityColor;

  /// No description provided for @matchSimilarityMood.
  ///
  /// In ko, this message translates to:
  /// **'분위기'**
  String get matchSimilarityMood;

  /// No description provided for @matchSimilarityObjects.
  ///
  /// In ko, this message translates to:
  /// **'사물'**
  String get matchSimilarityObjects;

  /// No description provided for @matchSimilarityScene.
  ///
  /// In ko, this message translates to:
  /// **'장면'**
  String get matchSimilarityScene;

  /// No description provided for @matchSimilaritySemanticsItem.
  ///
  /// In ko, this message translates to:
  /// **'{label} {value}'**
  String matchSimilaritySemanticsItem(String label, String value);

  /// No description provided for @matchSimilaritySemanticsLabel.
  ///
  /// In ko, this message translates to:
  /// **'닮은 정도: {summary}'**
  String matchSimilaritySemanticsLabel(String summary);

  /// No description provided for @matchUnsupportedPostcardPermission.
  ///
  /// In ko, this message translates to:
  /// **'지원하지 않는 엽서 발송 상태입니다: {value}'**
  String matchUnsupportedPostcardPermission(String value);

  /// No description provided for @momentDateWithDay.
  ///
  /// In ko, this message translates to:
  /// **'{date} · {day}일째'**
  String momentDateWithDay(String date, int day);

  /// No description provided for @momentDeleteDialogConfirm.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중단하고 삭제'**
  String get momentDeleteDialogConfirm;

  /// No description provided for @momentDeleteDialogIrreversible.
  ///
  /// In ko, this message translates to:
  /// **'삭제한 사진은 앱에서 되돌릴 수 없어요.'**
  String get momentDeleteDialogIrreversible;

  /// No description provided for @momentDeleteDialogKeep.
  ///
  /// In ko, this message translates to:
  /// **'계속 탐색하기'**
  String get momentDeleteDialogKeep;

  /// No description provided for @momentDeleteDialogMessage.
  ///
  /// In ko, this message translates to:
  /// **'삭제한 사진으로는 더 이상 닮은 장면을 찾지 않아요.'**
  String get momentDeleteDialogMessage;

  /// No description provided for @momentDeleteDialogNoteNoMatch.
  ///
  /// In ko, this message translates to:
  /// **'이 장면으로 더 이상 매칭하지 않아요'**
  String get momentDeleteDialogNoteNoMatch;

  /// No description provided for @momentDeleteDialogNoteRemoved.
  ///
  /// In ko, this message translates to:
  /// **'사진이 나의 순간들에서 삭제돼요'**
  String get momentDeleteDialogNoteRemoved;

  /// No description provided for @momentDeleteDialogNoteSearchStops.
  ///
  /// In ko, this message translates to:
  /// **'이 사진의 탐색을 중단해요'**
  String get momentDeleteDialogNoteSearchStops;

  /// No description provided for @momentDeleteDialogTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 장면의 탐색을\n중단할까요?'**
  String get momentDeleteDialogTitle;

  /// No description provided for @momentDeleteFailed.
  ///
  /// In ko, this message translates to:
  /// **'삭제하지 못했어요. 다시 시도해주세요.'**
  String get momentDeleteFailed;

  /// No description provided for @momentDeletePhotoSemantics.
  ///
  /// In ko, this message translates to:
  /// **'삭제할 사진'**
  String get momentDeletePhotoSemantics;

  /// No description provided for @momentDeletedBody.
  ///
  /// In ko, this message translates to:
  /// **'사진을 지우고, 이 사진으로\n닮은 장면을 찾던 탐색도 멈췄어요.'**
  String get momentDeletedBody;

  /// No description provided for @momentDeletedHeadline.
  ///
  /// In ko, this message translates to:
  /// **'이 장면을 놓아주었어요.'**
  String get momentDeletedHeadline;

  /// No description provided for @momentDeletedManageTitle.
  ///
  /// In ko, this message translates to:
  /// **'순간 관리'**
  String get momentDeletedManageTitle;

  /// No description provided for @momentDeletedNextRecordAvailable.
  ///
  /// In ko, this message translates to:
  /// **'오늘 등록 가능'**
  String get momentDeletedNextRecordAvailable;

  /// No description provided for @momentDeletedNextRecordCheckToday.
  ///
  /// In ko, this message translates to:
  /// **'오늘 화면에서 확인'**
  String get momentDeletedNextRecordCheckToday;

  /// No description provided for @momentDeletedNextRecordLabel.
  ///
  /// In ko, this message translates to:
  /// **'다음 기록'**
  String get momentDeletedNextRecordLabel;

  /// No description provided for @momentDeletedNextRecordUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'오늘 등록 불가'**
  String get momentDeletedNextRecordUnavailable;

  /// No description provided for @momentDeletedSearchLabel.
  ///
  /// In ko, this message translates to:
  /// **'닮은 장면 탐색'**
  String get momentDeletedSearchLabel;

  /// No description provided for @momentDeletedSelectedPhoto.
  ///
  /// In ko, this message translates to:
  /// **'선택한 사진'**
  String get momentDeletedSelectedPhoto;

  /// No description provided for @momentDeletedStatusDeleted.
  ///
  /// In ko, this message translates to:
  /// **'삭제됨'**
  String get momentDeletedStatusDeleted;

  /// No description provided for @momentDeletedStatusStopped.
  ///
  /// In ko, this message translates to:
  /// **'중단됨'**
  String get momentDeletedStatusStopped;

  /// No description provided for @momentDetailDateTime.
  ///
  /// In ko, this message translates to:
  /// **'{month}월 {day}일 {time}'**
  String momentDetailDateTime(String month, int day, String time);

  /// No description provided for @momentDetailExpiredArchivedNote.
  ///
  /// In ko, this message translates to:
  /// **'순간들의 지나간 순간에 보관됐어요.'**
  String get momentDetailExpiredArchivedNote;

  /// No description provided for @momentDetailExpiredHeadline.
  ///
  /// In ko, this message translates to:
  /// **'이번에는 평행한 순간을\n만나지 못했어요.'**
  String get momentDetailExpiredHeadline;

  /// No description provided for @momentDetailExpiredProgressSemantics.
  ///
  /// In ko, this message translates to:
  /// **'7일 탐색 종료, 매칭되지 않음'**
  String get momentDetailExpiredProgressSemantics;

  /// No description provided for @momentDetailExpiredStillYours.
  ///
  /// In ko, this message translates to:
  /// **'그래도 이 장면은 당신의 하루로 남아 있어요.'**
  String get momentDetailExpiredStillYours;

  /// No description provided for @momentDetailLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'순간을 불러오지 못했어요.'**
  String get momentDetailLoadFailed;

  /// No description provided for @momentDetailMatchedBody.
  ///
  /// In ko, this message translates to:
  /// **'당신이 남긴 사진이 닮은 장면과 이어졌어요.'**
  String get momentDetailMatchedBody;

  /// No description provided for @momentDetailMetaFound.
  ///
  /// In ko, this message translates to:
  /// **'{dateTime} · 발견'**
  String momentDetailMetaFound(String dateTime);

  /// No description provided for @momentDetailMetaPast.
  ///
  /// In ko, this message translates to:
  /// **'{dateTime} · 지나간 순간 · 7일 탐색'**
  String momentDetailMetaPast(String dateTime);

  /// No description provided for @momentDetailMetaSearching.
  ///
  /// In ko, this message translates to:
  /// **'{dateTime} · 탐색 중 {day}일째'**
  String momentDetailMetaSearching(String dateTime, int day);

  /// No description provided for @momentDetailNotFound.
  ///
  /// In ko, this message translates to:
  /// **'이 순간을 찾을 수 없어요.'**
  String get momentDetailNotFound;

  /// No description provided for @momentDetailPhotoSemantics.
  ///
  /// In ko, this message translates to:
  /// **'내가 남긴 사진'**
  String get momentDetailPhotoSemantics;

  /// No description provided for @momentDetailPrivacyNote.
  ///
  /// In ko, this message translates to:
  /// **'사진의 촬영 정보는 상대에게 공개되지 않아요.'**
  String get momentDetailPrivacyNote;

  /// No description provided for @momentDetailProgressSemantics.
  ///
  /// In ko, this message translates to:
  /// **'7일 탐색 중 {day}일 차'**
  String momentDetailProgressSemantics(int day);

  /// No description provided for @momentDetailRowPeriod.
  ///
  /// In ko, this message translates to:
  /// **'탐색 기간'**
  String get momentDetailRowPeriod;

  /// No description provided for @momentDetailRowPeriodMatched.
  ///
  /// In ko, this message translates to:
  /// **'매칭 완료'**
  String get momentDetailRowPeriodMatched;

  /// No description provided for @momentDetailRowPeriodRecent.
  ///
  /// In ko, this message translates to:
  /// **'최근 7일'**
  String get momentDetailRowPeriodRecent;

  /// No description provided for @momentDetailRowResult.
  ///
  /// In ko, this message translates to:
  /// **'탐색 결과'**
  String get momentDetailRowResult;

  /// No description provided for @momentDetailRowResultUnmatched.
  ///
  /// In ko, this message translates to:
  /// **'매칭되지 않음'**
  String get momentDetailRowResultUnmatched;

  /// No description provided for @momentDetailRowStatus.
  ///
  /// In ko, this message translates to:
  /// **'탐색 상태'**
  String get momentDetailRowStatus;

  /// No description provided for @momentDetailRowStatusComparing.
  ///
  /// In ko, this message translates to:
  /// **'구도 · 빛 · 분위기 비교 중'**
  String get momentDetailRowStatusComparing;

  /// No description provided for @momentDetailRowStatusFound.
  ///
  /// In ko, this message translates to:
  /// **'닮은 장면 발견'**
  String get momentDetailRowStatusFound;

  /// No description provided for @momentDetailSearchingHeadline.
  ///
  /// In ko, this message translates to:
  /// **'당신이 남긴 순간과\n닮은 장면을 찾고 있어요.'**
  String get momentDetailSearchingHeadline;

  /// No description provided for @momentDetailSearchingHeadlineTitledEul.
  ///
  /// In ko, this message translates to:
  /// **'{title}을\n닮은 장면을 찾고 있어요.'**
  String momentDetailSearchingHeadlineTitledEul(String title);

  /// No description provided for @momentDetailSearchingHeadlineTitledReul.
  ///
  /// In ko, this message translates to:
  /// **'{title}를\n닮은 장면을 찾고 있어요.'**
  String momentDetailSearchingHeadlineTitledReul(String title);

  /// No description provided for @momentDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'나의 순간'**
  String get momentDetailTitle;

  /// No description provided for @momentExpiredCardDateLabel.
  ///
  /// In ko, this message translates to:
  /// **'{date} · 7일 탐색'**
  String momentExpiredCardDateLabel(String date);

  /// No description provided for @momentExpiredCardEnded.
  ///
  /// In ko, this message translates to:
  /// **'7일 탐색이 종료됐어요.'**
  String get momentExpiredCardEnded;

  /// No description provided for @momentExpiredCardFallbackTitle.
  ///
  /// In ko, this message translates to:
  /// **'지나간 순간'**
  String get momentExpiredCardFallbackTitle;

  /// No description provided for @momentExpiredCardSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{title}, 7일 탐색 종료, 장면 다시 보기'**
  String momentExpiredCardSemantics(String title);

  /// No description provided for @momentExpiredCardViewAgain.
  ///
  /// In ko, this message translates to:
  /// **'장면 다시 보기'**
  String get momentExpiredCardViewAgain;

  /// No description provided for @momentExpiredListEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'탐색이 끝난 사진은\n여기에 소중히 남겨둘게요.'**
  String get momentExpiredListEmptyBody;

  /// No description provided for @momentExpiredListLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'지나간 순간을 불러오지 못했어요.'**
  String get momentExpiredListLoadFailed;

  /// No description provided for @momentGalleryMatchedFallbackTitle.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간'**
  String get momentGalleryMatchedFallbackTitle;

  /// No description provided for @momentGalleryPostcardNew.
  ///
  /// In ko, this message translates to:
  /// **'새 엽서'**
  String get momentGalleryPostcardNew;

  /// No description provided for @momentGalleryPostcardWaiting.
  ///
  /// In ko, this message translates to:
  /// **'기다리는 중'**
  String get momentGalleryPostcardWaiting;

  /// No description provided for @momentGalleryRecordedFallbackTitle.
  ///
  /// In ko, this message translates to:
  /// **'기록한 장면'**
  String get momentGalleryRecordedFallbackTitle;

  /// No description provided for @momentGallerySemantics.
  ///
  /// In ko, this message translates to:
  /// **'{date}, {title}'**
  String momentGallerySemantics(String date, String title);

  /// No description provided for @momentGallerySemanticsPostcard.
  ///
  /// In ko, this message translates to:
  /// **'{date}, {title}, {postcard}'**
  String momentGallerySemanticsPostcard(
    String date,
    String title,
    String postcard,
  );

  /// No description provided for @momentGallerySemanticsSearching.
  ///
  /// In ko, this message translates to:
  /// **'{date}, {title}, {days}일 남음'**
  String momentGallerySemanticsSearching(String date, String title, int days);

  /// No description provided for @momentKeptFallbackTitle.
  ///
  /// In ko, this message translates to:
  /// **'기억에 남겨둔 순간'**
  String get momentKeptFallbackTitle;

  /// No description provided for @momentListInvalidData.
  ///
  /// In ko, this message translates to:
  /// **'순간 목록 응답의 data 형식이 올바르지 않습니다.'**
  String get momentListInvalidData;

  /// No description provided for @momentListInvalidNextPage.
  ///
  /// In ko, this message translates to:
  /// **'순간 목록의 다음 페이지 정보가 올바르지 않습니다.'**
  String get momentListInvalidNextPage;

  /// No description provided for @momentListLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'순간 목록을 불러오지 못했습니다.'**
  String get momentListLoadFailed;

  /// No description provided for @momentLoadMore.
  ///
  /// In ko, this message translates to:
  /// **'더 보기'**
  String get momentLoadMore;

  /// No description provided for @momentLoadMoreFailed.
  ///
  /// In ko, this message translates to:
  /// **'다음 순간들을 불러오지 못했어요.'**
  String get momentLoadMoreFailed;

  /// No description provided for @momentLoadingMore.
  ///
  /// In ko, this message translates to:
  /// **'불러오는 중…'**
  String get momentLoadingMore;

  /// No description provided for @momentManageDeleteDescription.
  ///
  /// In ko, this message translates to:
  /// **'사진을 삭제하고 이 장면의 탐색을 중단해요.'**
  String get momentManageDeleteDescription;

  /// No description provided for @momentManageDeleteNote.
  ///
  /// In ko, this message translates to:
  /// **'매칭된 이후에는 이 메뉴에서 사진을 삭제할 수 없어요.'**
  String get momentManageDeleteNote;

  /// No description provided for @momentManageDeleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중단 및 사진 삭제'**
  String get momentManageDeleteTitle;

  /// No description provided for @momentManageNotificationDescription.
  ///
  /// In ko, this message translates to:
  /// **'모든 순간의 매칭·7일 탐색 종료 알림에 적용돼요.'**
  String get momentManageNotificationDescription;

  /// No description provided for @momentManageNotificationLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림 설정을 불러오지 못했어요.'**
  String get momentManageNotificationLoadFailed;

  /// No description provided for @momentManageNotificationLoading.
  ///
  /// In ko, this message translates to:
  /// **'알림 설정을 불러오는 중'**
  String get momentManageNotificationLoading;

  /// No description provided for @momentManageNotificationMixed.
  ///
  /// In ko, this message translates to:
  /// **'현재 두 알림 설정이 달라요. 켜면 둘 다 받아요.'**
  String get momentManageNotificationMixed;

  /// No description provided for @momentManageNotificationSaveFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림 설정을 저장하지 못했어요. 다시 시도해주세요.'**
  String get momentManageNotificationSaveFailed;

  /// No description provided for @momentManageNotificationTitle.
  ///
  /// In ko, this message translates to:
  /// **'탐색 결과 알림'**
  String get momentManageNotificationTitle;

  /// No description provided for @momentManageSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중인 사진 관리'**
  String get momentManageSheetTitle;

  /// No description provided for @momentManagementInvalidData.
  ///
  /// In ko, this message translates to:
  /// **'사진 관리 응답의 data 형식이 올바르지 않습니다.'**
  String get momentManagementInvalidData;

  /// No description provided for @momentManagementRequestFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진 관리 요청을 처리하지 못했습니다.'**
  String get momentManagementRequestFailed;

  /// No description provided for @momentMatchedCardDateLabel.
  ///
  /// In ko, this message translates to:
  /// **'{date} · {ago}'**
  String momentMatchedCardDateLabel(String date, String ago);

  /// No description provided for @momentMatchedCardPostcardBlocked.
  ///
  /// In ko, this message translates to:
  /// **'지금은 엽서를 보낼 수 없어요'**
  String get momentMatchedCardPostcardBlocked;

  /// No description provided for @momentMatchedCardPostcardNotSent.
  ///
  /// In ko, this message translates to:
  /// **'엽서 한 장을 건네보세요'**
  String get momentMatchedCardPostcardNotSent;

  /// No description provided for @momentMatchedCardPostcardReceived.
  ///
  /// In ko, this message translates to:
  /// **'새 엽서가 도착했어요'**
  String get momentMatchedCardPostcardReceived;

  /// No description provided for @momentMatchedCardPostcardReceivedRead.
  ///
  /// In ko, this message translates to:
  /// **'받은 엽서를 보관했어요'**
  String get momentMatchedCardPostcardReceivedRead;

  /// No description provided for @momentMatchedCardPostcardSent.
  ///
  /// In ko, this message translates to:
  /// **'내가 엽서를 보냈어요'**
  String get momentMatchedCardPostcardSent;

  /// No description provided for @momentMatchedCardPostcardUnknown.
  ///
  /// In ko, this message translates to:
  /// **'엽서를 확인해 보세요'**
  String get momentMatchedCardPostcardUnknown;

  /// No description provided for @momentMatchedCardPostcardWaiting.
  ///
  /// In ko, this message translates to:
  /// **'상대의 엽서를 기다리는 중'**
  String get momentMatchedCardPostcardWaiting;

  /// No description provided for @momentMatchedCardView.
  ///
  /// In ko, this message translates to:
  /// **'평행한 순간 보기'**
  String get momentMatchedCardView;

  /// No description provided for @momentMatchedDataMissing.
  ///
  /// In ko, this message translates to:
  /// **'매칭 완료 순간의 매칭 정보가 부족합니다.'**
  String get momentMatchedDataMissing;

  /// No description provided for @momentMatchedListEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간을 찾으면\n여기에 모아 보여드릴게요.'**
  String get momentMatchedListEmptyBody;

  /// No description provided for @momentMatchedListEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'발견한 순간이 없어요.'**
  String get momentMatchedListEmptyTitle;

  /// No description provided for @momentMatchedListHint.
  ///
  /// In ko, this message translates to:
  /// **'두 장면을 누르면 매칭 상세와 엽서를 확인할 수 있어요.'**
  String get momentMatchedListHint;

  /// No description provided for @momentMatchedListLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'발견한 순간을 불러오지 못했어요.'**
  String get momentMatchedListLoadFailed;

  /// No description provided for @momentMonthAll.
  ///
  /// In ko, this message translates to:
  /// **'전체 기간'**
  String get momentMonthAll;

  /// No description provided for @momentMonthName.
  ///
  /// In ko, this message translates to:
  /// **'{month}월'**
  String momentMonthName(String month);

  /// No description provided for @momentMonthNextYear.
  ///
  /// In ko, this message translates to:
  /// **'다음 연도'**
  String get momentMonthNextYear;

  /// No description provided for @momentMonthPreviousYear.
  ///
  /// In ko, this message translates to:
  /// **'이전 연도'**
  String get momentMonthPreviousYear;

  /// No description provided for @momentMonthSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'기간 선택'**
  String get momentMonthSheetTitle;

  /// No description provided for @momentMonthYear.
  ///
  /// In ko, this message translates to:
  /// **'{year}년'**
  String momentMonthYear(int year);

  /// No description provided for @momentMonthlySummaryInvalidData.
  ///
  /// In ko, this message translates to:
  /// **'월별 시선 요약 응답 형식이 올바르지 않습니다.'**
  String get momentMonthlySummaryInvalidData;

  /// No description provided for @momentMonthlySummaryLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'월별 시선 요약을 불러오지 못했습니다.'**
  String get momentMonthlySummaryLoadFailed;

  /// No description provided for @momentPageTitle.
  ///
  /// In ko, this message translates to:
  /// **'순간들'**
  String get momentPageTitle;

  /// No description provided for @momentSearchingCardFallbackTitle.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중인 사진'**
  String get momentSearchingCardFallbackTitle;

  /// No description provided for @momentSearchingCardSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{title}, {day}일 차, {days}일 남음'**
  String momentSearchingCardSemantics(String title, int day, int days);

  /// No description provided for @momentSearchingDataMissing.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중인 순간의 탐색 진행 정보가 부족합니다.'**
  String get momentSearchingDataMissing;

  /// No description provided for @momentSearchingListEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 사진을 남기면\n닮은 순간을 찾아볼게요.'**
  String get momentSearchingListEmptyBody;

  /// No description provided for @momentSearchingListLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중인 순간을 불러오지 못했어요.'**
  String get momentSearchingListLoadFailed;

  /// No description provided for @momentSectionFound.
  ///
  /// In ko, this message translates to:
  /// **'발견'**
  String get momentSectionFound;

  /// No description provided for @momentSectionFoundCount.
  ///
  /// In ko, this message translates to:
  /// **'발견 {count}'**
  String momentSectionFoundCount(int count);

  /// No description provided for @momentSectionFoundEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 발견한 순간이 없어요.'**
  String get momentSectionFoundEmpty;

  /// No description provided for @momentSectionPast.
  ///
  /// In ko, this message translates to:
  /// **'지나간 순간'**
  String get momentSectionPast;

  /// No description provided for @momentSectionPastCount.
  ///
  /// In ko, this message translates to:
  /// **'지나간 순간 {count}'**
  String momentSectionPastCount(int count);

  /// No description provided for @momentSectionPastEmpty.
  ///
  /// In ko, this message translates to:
  /// **'지나간 순간이 없어요.'**
  String get momentSectionPastEmpty;

  /// No description provided for @momentSectionSearchingCount.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중 {count}'**
  String momentSectionSearchingCount(int count);

  /// No description provided for @momentSectionSearchingEmpty.
  ///
  /// In ko, this message translates to:
  /// **'탐색 중인 순간이 없어요.'**
  String get momentSectionSearchingEmpty;

  /// No description provided for @momentUnmatchedStillYours.
  ///
  /// In ko, this message translates to:
  /// **'연결되지 않은 사진도 당신의 하루로 계속 남아 있어요.'**
  String get momentUnmatchedStillYours;

  /// No description provided for @momentUnsupportedStatus.
  ///
  /// In ko, this message translates to:
  /// **'지원하지 않는 순간 상태입니다: {status}'**
  String momentUnsupportedStatus(String status);

  /// No description provided for @notificationDataListLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림 목록을 불러오지 못했습니다.'**
  String get notificationDataListLoadFailed;

  /// No description provided for @notificationDataMarkReadFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림을 읽음 처리하지 못했습니다.'**
  String get notificationDataMarkReadFailed;

  /// No description provided for @notificationDelete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get notificationDelete;

  /// No description provided for @notificationDeleteAction.
  ///
  /// In ko, this message translates to:
  /// **'알림 삭제'**
  String get notificationDeleteAction;

  /// No description provided for @notificationDeleteFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림을 삭제하지 못했어요. 다시 시도해주세요.'**
  String get notificationDeleteFailed;

  /// No description provided for @notificationEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 도착한 알림이 없어요.'**
  String get notificationEmpty;

  /// No description provided for @notificationEmptyUnread.
  ///
  /// In ko, this message translates to:
  /// **'새 알림을 모두 확인했어요.'**
  String get notificationEmptyUnread;

  /// No description provided for @notificationFilterAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get notificationFilterAll;

  /// No description provided for @notificationFilterUnread.
  ///
  /// In ko, this message translates to:
  /// **'안 읽음'**
  String get notificationFilterUnread;

  /// No description provided for @notificationLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림을 불러오지 못했어요.'**
  String get notificationLoadFailed;

  /// No description provided for @notificationLoadMoreFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림을 더 불러오지 못했어요.'**
  String get notificationLoadMoreFailed;

  /// No description provided for @notificationMarkAllRead.
  ///
  /// In ko, this message translates to:
  /// **'모두 읽음'**
  String get notificationMarkAllRead;

  /// No description provided for @notificationMarkAllReadFailed.
  ///
  /// In ko, this message translates to:
  /// **'모든 알림을 읽음 처리하지 못했어요.'**
  String get notificationMarkAllReadFailed;

  /// No description provided for @notificationMarkReadFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림을 읽음 처리하지 못했어요.'**
  String get notificationMarkReadFailed;

  /// No description provided for @notificationShowAll.
  ///
  /// In ko, this message translates to:
  /// **'전체 알림 보기'**
  String get notificationShowAll;

  /// No description provided for @notificationTimeDateAt.
  ///
  /// In ko, this message translates to:
  /// **'{date} {time}'**
  String notificationTimeDateAt(String date, String time);

  /// No description provided for @notificationTimeHoursAgo.
  ///
  /// In ko, this message translates to:
  /// **'{hours}시간 전'**
  String notificationTimeHoursAgo(int hours);

  /// No description provided for @notificationTimeJustNow.
  ///
  /// In ko, this message translates to:
  /// **'방금 전'**
  String get notificationTimeJustNow;

  /// No description provided for @notificationTimeMinutesAgo.
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 전'**
  String notificationTimeMinutesAgo(int minutes);

  /// No description provided for @notificationTimeYesterdayAt.
  ///
  /// In ko, this message translates to:
  /// **'어제 {time}'**
  String notificationTimeYesterdayAt(String time);

  /// No description provided for @notificationTitle.
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get notificationTitle;

  /// No description provided for @notificationUnreadLabel.
  ///
  /// In ko, this message translates to:
  /// **'읽지 않음'**
  String get notificationUnreadLabel;

  /// No description provided for @onboardingFirstDescription.
  ///
  /// In ko, this message translates to:
  /// **'잘 찍은 사진보다 오늘 마음에 남은 장면을\n부담 없이 한 장 기록해보세요.'**
  String get onboardingFirstDescription;

  /// No description provided for @onboardingFirstTitle.
  ///
  /// In ko, this message translates to:
  /// **'하루에서, 한 장만 남겨요.'**
  String get onboardingFirstTitle;

  /// No description provided for @onboardingNext.
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get onboardingNext;

  /// No description provided for @onboardingSecondDescription.
  ///
  /// In ko, this message translates to:
  /// **'다른 누군가가 기록한 장면 중\n구도와 빛, 분위기가 닮은 한 장을 연결해요.'**
  String get onboardingSecondDescription;

  /// No description provided for @onboardingSecondTitle.
  ///
  /// In ko, this message translates to:
  /// **'7일 동안, 닮은 시선을 찾아요.'**
  String get onboardingSecondTitle;

  /// No description provided for @onboardingSecondWithinSevenDays.
  ///
  /// In ko, this message translates to:
  /// **'7일 안에'**
  String get onboardingSecondWithinSevenDays;

  /// No description provided for @onboardingSplashCaption.
  ///
  /// In ko, this message translates to:
  /// **'서로 다른 하루가\n잠시 서로를 닮았어요.'**
  String get onboardingSplashCaption;

  /// No description provided for @onboardingSplashCheckFailed.
  ///
  /// In ko, this message translates to:
  /// **'로그인 상태를 확인하지 못했어요.\n연결을 확인하고 다시 시도해 주세요.'**
  String get onboardingSplashCheckFailed;

  /// No description provided for @onboardingSplashTagline.
  ///
  /// In ko, this message translates to:
  /// **'사진 한 장에서 시작되는 우연'**
  String get onboardingSplashTagline;

  /// No description provided for @onboardingStart.
  ///
  /// In ko, this message translates to:
  /// **'DALM 시작하기'**
  String get onboardingStart;

  /// No description provided for @onboardingThirdDescription.
  ///
  /// In ko, this message translates to:
  /// **'실시간 채팅 대신 단 한 번의 마음을\n익명의 엽서로 조용히 건넬 수 있어요.'**
  String get onboardingThirdDescription;

  /// No description provided for @onboardingThirdPostcardSample.
  ///
  /// In ko, this message translates to:
  /// **'오늘 당신의 장면 너머에\n제 하루도 조금 다르게 보였어요.'**
  String get onboardingThirdPostcardSample;

  /// No description provided for @onboardingThirdTitle.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간에, 엽서 한 장.'**
  String get onboardingThirdTitle;

  /// No description provided for @photoAnalysisContinuesNote.
  ///
  /// In ko, this message translates to:
  /// **'앱을 닫아도 등록한 사진의 분석은 계속돼요.'**
  String get photoAnalysisContinuesNote;

  /// No description provided for @photoAnalysisErrorEmptyResponse.
  ///
  /// In ko, this message translates to:
  /// **'사진 상태 응답이 비어 있습니다.'**
  String get photoAnalysisErrorEmptyResponse;

  /// No description provided for @photoAnalysisErrorInvalidData.
  ///
  /// In ko, this message translates to:
  /// **'사진 상태 응답의 data 형식이 올바르지 않습니다.'**
  String get photoAnalysisErrorInvalidData;

  /// No description provided for @photoAnalysisErrorNotReady.
  ///
  /// In ko, this message translates to:
  /// **'사진 분석 결과가 아직 준비되지 않았습니다.'**
  String get photoAnalysisErrorNotReady;

  /// No description provided for @photoAnalysisErrorStatusCheckFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진 상태를 확인하지 못했습니다.'**
  String get photoAnalysisErrorStatusCheckFailed;

  /// No description provided for @photoAnalysisErrorUnsupportedStatus.
  ///
  /// In ko, this message translates to:
  /// **'지원하지 않는 사진 분석 상태입니다.'**
  String get photoAnalysisErrorUnsupportedStatus;

  /// No description provided for @photoAnalysisHeadline.
  ///
  /// In ko, this message translates to:
  /// **'사진 속 빛과 구도를 읽고 있어요.'**
  String get photoAnalysisHeadline;

  /// No description provided for @photoAnalysisImageSemantics.
  ///
  /// In ko, this message translates to:
  /// **'분석 중인 오늘의 장면'**
  String get photoAnalysisImageSemantics;

  /// No description provided for @photoAnalysisSlowNotice.
  ///
  /// In ko, this message translates to:
  /// **'평소보다 조금 더 걸리고 있어요. 홈에서 기다려도 괜찮아요.'**
  String get photoAnalysisSlowNotice;

  /// No description provided for @photoAnalysisStatusFailedBody.
  ///
  /// In ko, this message translates to:
  /// **'사진은 이미 접수됐어요.\n다시 업로드할 필요 없이\n상태만 확인해 주세요.'**
  String get photoAnalysisStatusFailedBody;

  /// No description provided for @photoAnalysisStatusFailedHeadline.
  ///
  /// In ko, this message translates to:
  /// **'사진 상태를 확인하지 못했어요.'**
  String get photoAnalysisStatusFailedHeadline;

  /// No description provided for @photoAnalysisStatusRecheck.
  ///
  /// In ko, this message translates to:
  /// **'다시 확인하기'**
  String get photoAnalysisStatusRecheck;

  /// No description provided for @photoAnalysisStatusTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 상태 확인'**
  String get photoAnalysisStatusTitle;

  /// No description provided for @photoAnalysisStatusWaitingBody.
  ///
  /// In ko, this message translates to:
  /// **'오늘 화면에서 나중에\n분석 결과를 확인할 수 있어요.'**
  String get photoAnalysisStatusWaitingBody;

  /// No description provided for @photoAnalysisStatusWaitingHeadline.
  ///
  /// In ko, this message translates to:
  /// **'사진을 계속 분석하고 있어요.'**
  String get photoAnalysisStatusWaitingHeadline;

  /// No description provided for @photoAnalysisStepLightAndColor.
  ///
  /// In ko, this message translates to:
  /// **'빛과 색'**
  String get photoAnalysisStepLightAndColor;

  /// No description provided for @photoAnalysisStepSafety.
  ///
  /// In ko, this message translates to:
  /// **'안전 확인'**
  String get photoAnalysisStepSafety;

  /// No description provided for @photoAnalysisStepScene.
  ///
  /// In ko, this message translates to:
  /// **'장면 이해'**
  String get photoAnalysisStepScene;

  /// No description provided for @photoAnalysisStepUpload.
  ///
  /// In ko, this message translates to:
  /// **'사진 올리기'**
  String get photoAnalysisStepUpload;

  /// No description provided for @photoAnalysisSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'잠시만 기다리면 오늘의 탐색이 시작돼요.'**
  String get photoAnalysisSubtitle;

  /// No description provided for @photoAnalysisTitle.
  ///
  /// In ko, this message translates to:
  /// **'장면을 읽는 중'**
  String get photoAnalysisTitle;

  /// No description provided for @photoAnalysisUploadPercentSemantics.
  ///
  /// In ko, this message translates to:
  /// **'사진 올리는 중 {percent}퍼센트'**
  String photoAnalysisUploadPercentSemantics(int percent);

  /// No description provided for @photoAnalysisUploadRetrying.
  ///
  /// In ko, this message translates to:
  /// **'연결이 불안정해 다시 보내고 있어요 ({attempt}/{total})'**
  String photoAnalysisUploadRetrying(int attempt, int total);

  /// No description provided for @photoAnalysisUploadingHeadline.
  ///
  /// In ko, this message translates to:
  /// **'사진을 올리고 있어요.'**
  String get photoAnalysisUploadingHeadline;

  /// No description provided for @photoAnalysisUploadingSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'올리는 중 {percent}% · 다 올리면 바로 장면을 읽기 시작해요.'**
  String photoAnalysisUploadingSubtitle(int percent);

  /// No description provided for @photoAnalysisWaitOnHome.
  ///
  /// In ko, this message translates to:
  /// **'홈에서 기다리기'**
  String get photoAnalysisWaitOnHome;

  /// No description provided for @photoBackToTodayScreen.
  ///
  /// In ko, this message translates to:
  /// **'오늘 화면으로 돌아가기'**
  String get photoBackToTodayScreen;

  /// No description provided for @photoCameraPermissionAllow.
  ///
  /// In ko, this message translates to:
  /// **'카메라 사용 허용'**
  String get photoCameraPermissionAllow;

  /// No description provided for @photoCameraPermissionDeny.
  ///
  /// In ko, this message translates to:
  /// **'지금은 허용하지 않기'**
  String get photoCameraPermissionDeny;

  /// No description provided for @photoCameraPermissionMessage.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 사진을 촬영하기 위해 사용하며 허락 없이 카메라를 실행하지 않아요.'**
  String get photoCameraPermissionMessage;

  /// No description provided for @photoCameraPermissionNote.
  ///
  /// In ko, this message translates to:
  /// **'설정에서 언제든 변경할 수 있어요.'**
  String get photoCameraPermissionNote;

  /// No description provided for @photoCameraPermissionTitle.
  ///
  /// In ko, this message translates to:
  /// **'카메라 사용 권한이 필요해요'**
  String get photoCameraPermissionTitle;

  /// No description provided for @photoCameraSettingsMessage.
  ///
  /// In ko, this message translates to:
  /// **'카메라 권한이 꺼져 있어요. 앱 설정에서 카메라 권한을 켜면 촬영할 수 있어요.'**
  String get photoCameraSettingsMessage;

  /// No description provided for @photoCameraSettingsOpen.
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get photoCameraSettingsOpen;

  /// No description provided for @photoCameraSettingsTitle.
  ///
  /// In ko, this message translates to:
  /// **'설정에서 카메라를 허용해 주세요'**
  String get photoCameraSettingsTitle;

  /// No description provided for @photoCropExportFailed.
  ///
  /// In ko, this message translates to:
  /// **'편집한 사진을 기기에 저장하지 못했어요. 저장 공간을 확인한 뒤 다시 시도해 주세요.'**
  String get photoCropExportFailed;

  /// No description provided for @photoCropFixedRatio.
  ///
  /// In ko, this message translates to:
  /// **'고정 비율'**
  String get photoCropFixedRatio;

  /// No description provided for @photoCropHint.
  ///
  /// In ko, this message translates to:
  /// **'손가락으로 확대하고 움직여 장면을 맞춰주세요.'**
  String get photoCropHint;

  /// No description provided for @photoCropNext.
  ///
  /// In ko, this message translates to:
  /// **'다음'**
  String get photoCropNext;

  /// No description provided for @photoCropReset.
  ///
  /// In ko, this message translates to:
  /// **'초기화'**
  String get photoCropReset;

  /// No description provided for @photoCropResetTooltip.
  ///
  /// In ko, this message translates to:
  /// **'사진 위치 초기화'**
  String get photoCropResetTooltip;

  /// No description provided for @photoCropRotate.
  ///
  /// In ko, this message translates to:
  /// **'회전'**
  String get photoCropRotate;

  /// No description provided for @photoCropRotateTooltip.
  ///
  /// In ko, this message translates to:
  /// **'사진 90도 회전'**
  String get photoCropRotateTooltip;

  /// No description provided for @photoCropTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 맞추기'**
  String get photoCropTitle;

  /// No description provided for @photoCropUploading.
  ///
  /// In ko, this message translates to:
  /// **'사진을 등록하고 있어요.'**
  String get photoCropUploading;

  /// No description provided for @photoCropUploadingSemantics.
  ///
  /// In ko, this message translates to:
  /// **'사진 등록 진행 중'**
  String get photoCropUploadingSemantics;

  /// No description provided for @photoRecordHeadline.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 장면을 남겼어요.'**
  String get photoRecordHeadline;

  /// No description provided for @photoRecordImageSemantics.
  ///
  /// In ko, this message translates to:
  /// **'오늘 기록으로 남긴 장면'**
  String get photoRecordImageSemantics;

  /// No description provided for @photoRecordSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'이제 닮은 시선이 도착할 때까지 천천히 기다려요.'**
  String get photoRecordSubtitle;

  /// No description provided for @photoRecordViewMyMoment.
  ///
  /// In ko, this message translates to:
  /// **'내 순간 자세히 보기'**
  String get photoRecordViewMyMoment;

  /// No description provided for @photoRejectedBodyDefault.
  ///
  /// In ko, this message translates to:
  /// **'사진 검증 기준을 충족하지 못했어요.\n다른 사진을 선택해 주세요.'**
  String get photoRejectedBodyDefault;

  /// No description provided for @photoRejectedBodyValidationFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진은 전송됐지만 검증을 마치지 못했어요. 잠시 후 오늘 화면에서 같은 사진을 다시 등록해 보세요.'**
  String get photoRejectedBodyValidationFailed;

  /// No description provided for @photoRejectedDeleteFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 삭제하지 못했어요. 다시 시도해 주세요.'**
  String get photoRejectedDeleteFailed;

  /// No description provided for @photoRejectedHeadline.
  ///
  /// In ko, this message translates to:
  /// **'장면을 충분히 읽지 못했어요.'**
  String get photoRejectedHeadline;

  /// No description provided for @photoRejectedHeadlineValidationFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 확인하지 못했어요.'**
  String get photoRejectedHeadlineValidationFailed;

  /// No description provided for @photoRejectedImageNotUploaded.
  ///
  /// In ko, this message translates to:
  /// **'이 사진은 업로드되지 않았어요.'**
  String get photoRejectedImageNotUploaded;

  /// No description provided for @photoRejectedImageSemantics.
  ///
  /// In ko, this message translates to:
  /// **'검증을 통과하지 못한 오늘의 장면'**
  String get photoRejectedImageSemantics;

  /// No description provided for @photoRejectedLeaveForLater.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 나중에 남기기'**
  String get photoRejectedLeaveForLater;

  /// No description provided for @photoRejectedNotStoredNote.
  ///
  /// In ko, this message translates to:
  /// **'거절된 사진과 AI 분석 정보는 서버에 저장되지 않아요.'**
  String get photoRejectedNotStoredNote;

  /// No description provided for @photoRejectedRetryLater.
  ///
  /// In ko, this message translates to:
  /// **'잠시 후 다시 시도하기'**
  String get photoRejectedRetryLater;

  /// No description provided for @photoRejectedTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진을 다시 골라주세요'**
  String get photoRejectedTitle;

  /// No description provided for @photoRejectedTitleValidationFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진 검증 오류'**
  String get photoRejectedTitleValidationFailed;

  /// No description provided for @photoRejectionReasonAdvertisement.
  ///
  /// In ko, this message translates to:
  /// **'광고성 이미지'**
  String get photoRejectionReasonAdvertisement;

  /// No description provided for @photoRejectionReasonDuplicatePhoto.
  ///
  /// In ko, this message translates to:
  /// **'중복 사진'**
  String get photoRejectionReasonDuplicatePhoto;

  /// No description provided for @photoRejectionReasonQrOrBarcode.
  ///
  /// In ko, this message translates to:
  /// **'QR·바코드 포함'**
  String get photoRejectionReasonQrOrBarcode;

  /// No description provided for @photoRejectionReasonScreenshot.
  ///
  /// In ko, this message translates to:
  /// **'화면 캡처 이미지'**
  String get photoRejectionReasonScreenshot;

  /// No description provided for @photoRejectionReasonSensitiveInformation.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 포함'**
  String get photoRejectionReasonSensitiveInformation;

  /// No description provided for @photoRejectionReasonSexualOrViolent.
  ///
  /// In ko, this message translates to:
  /// **'부적절한 콘텐츠'**
  String get photoRejectionReasonSexualOrViolent;

  /// No description provided for @photoRejectionReasonTextDominant.
  ///
  /// In ko, this message translates to:
  /// **'글자 비중이 높음'**
  String get photoRejectionReasonTextDominant;

  /// No description provided for @photoRejectionReasonTooBlurry.
  ///
  /// In ko, this message translates to:
  /// **'낮은 선명도'**
  String get photoRejectionReasonTooBlurry;

  /// No description provided for @photoRejectionReasonTooDark.
  ///
  /// In ko, this message translates to:
  /// **'빛 정보 부족'**
  String get photoRejectionReasonTooDark;

  /// No description provided for @photoRejectionReasonValidationFailed.
  ///
  /// In ko, this message translates to:
  /// **'일시적인 검증 오류'**
  String get photoRejectionReasonValidationFailed;

  /// No description provided for @photoRejectionReasonsLabel.
  ///
  /// In ko, this message translates to:
  /// **'확인하기 어려웠던 부분'**
  String get photoRejectionReasonsLabel;

  /// No description provided for @photoSearchCompareNote.
  ///
  /// In ko, this message translates to:
  /// **'업로드 사진이 {days}일 이내의 사진들과 비교돼요.'**
  String photoSearchCompareNote(int days);

  /// No description provided for @photoSearchDayProgress.
  ///
  /// In ko, this message translates to:
  /// **'{day}일째 / {total}일'**
  String photoSearchDayProgress(int day, int total);

  /// No description provided for @photoSearchDaysLater.
  ///
  /// In ko, this message translates to:
  /// **'{days}일 후'**
  String photoSearchDaysLater(int days);

  /// No description provided for @photoSearchStartTitle.
  ///
  /// In ko, this message translates to:
  /// **'평행한 순간 탐색 시작'**
  String get photoSearchStartTitle;

  /// No description provided for @photoSearchTimelineSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{total}일 탐색 중 {day}일 차'**
  String photoSearchTimelineSemantics(int total, int day);

  /// No description provided for @photoUploadAlbumDescription.
  ///
  /// In ko, this message translates to:
  /// **'최근 사진에서 한 장을 골라요.'**
  String get photoUploadAlbumDescription;

  /// No description provided for @photoUploadAlbumOpenFailed.
  ///
  /// In ko, this message translates to:
  /// **'앨범을 열지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get photoUploadAlbumOpenFailed;

  /// No description provided for @photoUploadAlbumTitle.
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 선택하기'**
  String get photoUploadAlbumTitle;

  /// No description provided for @photoUploadCameraDescription.
  ///
  /// In ko, this message translates to:
  /// **'지금 마주한 장면을 바로 남겨요.'**
  String get photoUploadCameraDescription;

  /// No description provided for @photoUploadCameraOpenFailed.
  ///
  /// In ko, this message translates to:
  /// **'카메라를 열지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get photoUploadCameraOpenFailed;

  /// No description provided for @photoUploadCameraPermissionCheckFailed.
  ///
  /// In ko, this message translates to:
  /// **'카메라 권한을 확인하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get photoUploadCameraPermissionCheckFailed;

  /// No description provided for @photoUploadCameraPermissionRestricted.
  ///
  /// In ko, this message translates to:
  /// **'이 기기에서는 카메라 권한을 변경할 수 없어요.'**
  String get photoUploadCameraPermissionRestricted;

  /// No description provided for @photoUploadCameraTitle.
  ///
  /// In ko, this message translates to:
  /// **'카메라로 촬영하기'**
  String get photoUploadCameraTitle;

  /// No description provided for @photoUploadErrorRegisterFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 등록하지 못했습니다.'**
  String get photoUploadErrorRegisterFailed;

  /// No description provided for @photoUploadFailureBadCertificate.
  ///
  /// In ko, this message translates to:
  /// **'서버와 안전하게 연결할 수 없어요. 잠시 후 다시 시도해 주세요.'**
  String get photoUploadFailureBadCertificate;

  /// No description provided for @photoUploadFailureBadRequest.
  ///
  /// In ko, this message translates to:
  /// **'서버가 등록 요청을 받아들이지 않았어요. 사진을 다시 선택해 주세요.'**
  String get photoUploadFailureBadRequest;

  /// No description provided for @photoUploadFailureCancelled.
  ///
  /// In ko, this message translates to:
  /// **'사진 전송이 중단됐어요.'**
  String get photoUploadFailureCancelled;

  /// No description provided for @photoUploadFailureConflict.
  ///
  /// In ko, this message translates to:
  /// **'지금은 이 사진을 등록할 수 없어요. 오늘 화면에서 등록 상태를 확인해 주세요.'**
  String get photoUploadFailureConflict;

  /// No description provided for @photoUploadFailureConnection.
  ///
  /// In ko, this message translates to:
  /// **'서버에 연결하지 못했어요. Wi-Fi나 모바일 데이터 연결을 확인해 주세요.'**
  String get photoUploadFailureConnection;

  /// No description provided for @photoUploadFailureConnectionTimeout.
  ///
  /// In ko, this message translates to:
  /// **'서버 연결 시간이 초과됐어요. 인터넷 연결을 확인하고 잠시 후 다시 시도해 주세요.'**
  String get photoUploadFailureConnectionTimeout;

  /// No description provided for @photoUploadFailureContentTypeMismatch.
  ///
  /// In ko, this message translates to:
  /// **'파일 내용과 사진 형식이 일치하지 않아요. 다른 사진을 선택해 주세요.'**
  String get photoUploadFailureContentTypeMismatch;

  /// No description provided for @photoUploadFailureDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'이미 등록한 사진이에요. 다른 사진을 선택해 주세요.'**
  String get photoUploadFailureDuplicate;

  /// No description provided for @photoUploadFailureFileSize.
  ///
  /// In ko, this message translates to:
  /// **'사진 용량 {size}'**
  String photoUploadFailureFileSize(String size);

  /// No description provided for @photoUploadFailureFileUnreadable.
  ///
  /// In ko, this message translates to:
  /// **'편집한 사진 파일을 읽을 수 없어요. 갤러리에서 사진을 다시 선택해 주세요.'**
  String get photoUploadFailureFileUnreadable;

  /// No description provided for @photoUploadFailureForbidden.
  ///
  /// In ko, this message translates to:
  /// **'현재 계정으로 사진을 등록할 수 없어요.'**
  String get photoUploadFailureForbidden;

  /// No description provided for @photoUploadFailureHeadlineBlocked.
  ///
  /// In ko, this message translates to:
  /// **'이 사진은 올릴 수 없어요'**
  String get photoUploadFailureHeadlineBlocked;

  /// No description provided for @photoUploadFailureHeadlineRetry.
  ///
  /// In ko, this message translates to:
  /// **'아직 보내지 못했어요'**
  String get photoUploadFailureHeadlineRetry;

  /// No description provided for @photoUploadFailureImageSemantics.
  ///
  /// In ko, this message translates to:
  /// **'업로드하지 못한 오늘의 장면'**
  String get photoUploadFailureImageSemantics;

  /// No description provided for @photoUploadFailureInvalidImage.
  ///
  /// In ko, this message translates to:
  /// **'열 수 없는 사진이에요. 다른 사진을 선택해 주세요.'**
  String get photoUploadFailureInvalidImage;

  /// No description provided for @photoUploadFailureInvalidRatio.
  ///
  /// In ko, this message translates to:
  /// **'사진을 4:5 비율로 다시 맞춘 뒤 등록해 주세요.'**
  String get photoUploadFailureInvalidRatio;

  /// No description provided for @photoUploadFailureLater.
  ///
  /// In ko, this message translates to:
  /// **'나중에'**
  String get photoUploadFailureLater;

  /// No description provided for @photoUploadFailureOnboardingRequired.
  ///
  /// In ko, this message translates to:
  /// **'가입 절차를 마친 뒤 사진을 등록할 수 있어요.'**
  String get photoUploadFailureOnboardingRequired;

  /// No description provided for @photoUploadFailureResolutionTooSmall.
  ///
  /// In ko, this message translates to:
  /// **'사진 해상도가 너무 낮아요. 더 선명한 원본 사진을 선택해 주세요.'**
  String get photoUploadFailureResolutionTooSmall;

  /// No description provided for @photoUploadFailureResponseTimeout.
  ///
  /// In ko, this message translates to:
  /// **'서버 응답이 늦어 등록 결과를 확인하지 못했어요. 사진은 이미 등록됐을 수 있어요.'**
  String get photoUploadFailureResponseTimeout;

  /// No description provided for @photoUploadFailureRetryNote.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도하면 오늘 등록됐는지부터 확인해요.'**
  String get photoUploadFailureRetryNote;

  /// No description provided for @photoUploadFailureRetryUnconfirmed.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도했지만 등록을 확인하지 못했어요.'**
  String get photoUploadFailureRetryUnconfirmed;

  /// No description provided for @photoUploadFailureSendTimeout.
  ///
  /// In ko, this message translates to:
  /// **'사진 전송 시간이 초과됐어요. 연결이 안정적인 곳에서 다시 시도해 주세요.'**
  String get photoUploadFailureSendTimeout;

  /// No description provided for @photoUploadFailureServerError.
  ///
  /// In ko, this message translates to:
  /// **'서버에서 사진을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get photoUploadFailureServerError;

  /// No description provided for @photoUploadFailureTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 등록'**
  String get photoUploadFailureTitle;

  /// No description provided for @photoUploadFailureTodayAlreadyExists.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 이미 사진을 등록했어요. 오늘 화면에서 확인해 주세요.'**
  String get photoUploadFailureTodayAlreadyExists;

  /// No description provided for @photoUploadFailureTodayCheckFailed.
  ///
  /// In ko, this message translates to:
  /// **'오늘 등록 여부를 확인하지 못해 재전송하지 않았어요. 잠시 후 다시 시도해 주세요.'**
  String get photoUploadFailureTodayCheckFailed;

  /// No description provided for @photoUploadFailureTooLarge.
  ///
  /// In ko, this message translates to:
  /// **'사진 용량이 너무 커요. 용량이 더 작은 사진을 선택해 주세요.'**
  String get photoUploadFailureTooLarge;

  /// No description provided for @photoUploadFailureTooManyRequests.
  ///
  /// In ko, this message translates to:
  /// **'요청이 많아요. 잠시 기다린 뒤 다시 시도해 주세요.'**
  String get photoUploadFailureTooManyRequests;

  /// No description provided for @photoUploadFailureTransformTimeout.
  ///
  /// In ko, this message translates to:
  /// **'서버 응답을 처리하는 시간이 길어져 등록 여부를 확인하지 못했어요.'**
  String get photoUploadFailureTransformTimeout;

  /// No description provided for @photoUploadFailureUnauthorized.
  ///
  /// In ko, this message translates to:
  /// **'로그인이 필요해요. 다시 로그인한 뒤 등록해 주세요.'**
  String get photoUploadFailureUnauthorized;

  /// No description provided for @photoUploadFailureUnknown.
  ///
  /// In ko, this message translates to:
  /// **'등록 결과를 확인하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get photoUploadFailureUnknown;

  /// No description provided for @photoUploadFailureUnsupportedFormat.
  ///
  /// In ko, this message translates to:
  /// **'지원하지 않는 사진 형식이에요. JPEG, PNG 또는 WEBP 사진을 선택해 주세요.'**
  String get photoUploadFailureUnsupportedFormat;

  /// No description provided for @photoUploadLostPhotoRestoreFailed.
  ///
  /// In ko, this message translates to:
  /// **'선택했던 사진을 복구하지 못했어요. 다시 선택해 주세요.'**
  String get photoUploadLostPhotoRestoreFailed;

  /// No description provided for @photoUploadPlaceholderRatioNote.
  ///
  /// In ko, this message translates to:
  /// **'4:5 세로 비율로 기록돼요.'**
  String get photoUploadPlaceholderRatioNote;

  /// No description provided for @photoUploadPlaceholderSemantics.
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 사진 고르기'**
  String get photoUploadPlaceholderSemantics;

  /// No description provided for @photoUploadPlaceholderTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 한 장'**
  String get photoUploadPlaceholderTitle;

  /// No description provided for @photoUploadPrivacyNote.
  ///
  /// In ko, this message translates to:
  /// **'사진은 공개 피드에 게시되지 않아요.'**
  String get photoUploadPrivacyNote;

  /// No description provided for @photoUploadRecoveryLogin.
  ///
  /// In ko, this message translates to:
  /// **'다시 로그인하기'**
  String get photoUploadRecoveryLogin;

  /// No description provided for @photoUploadRecoveryRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도하기'**
  String get photoUploadRecoveryRetry;

  /// No description provided for @postcardArchiveSectionReply.
  ///
  /// In ko, this message translates to:
  /// **'답장할 차례 {count}'**
  String postcardArchiveSectionReply(int count);

  /// No description provided for @postcardArchiveSectionWaiting.
  ///
  /// In ko, this message translates to:
  /// **'답장을 기다리는 중 {count}'**
  String postcardArchiveSectionWaiting(int count);

  /// No description provided for @postcardArchiveTitle.
  ///
  /// In ko, this message translates to:
  /// **'엽서함'**
  String get postcardArchiveTitle;

  /// No description provided for @postcardArrivedFromScene.
  ///
  /// In ko, this message translates to:
  /// **'{title}에서\n엽서가 왔어요'**
  String postcardArrivedFromScene(String title);

  /// No description provided for @postcardArrivedFromSender.
  ///
  /// In ko, this message translates to:
  /// **'{name} 님에게서\n엽서가 왔어요'**
  String postcardArrivedFromSender(String name);

  /// No description provided for @postcardComposeHint.
  ///
  /// In ko, this message translates to:
  /// **'상대에게 건네고 싶은 마음을 적어주세요.'**
  String get postcardComposeHint;

  /// No description provided for @postcardComposePrivacyDetail.
  ///
  /// In ko, this message translates to:
  /// **'보낸 후에는 수정하거나 취소할 수 없어요.'**
  String get postcardComposePrivacyDetail;

  /// No description provided for @postcardComposePrivacyTitle.
  ///
  /// In ko, this message translates to:
  /// **'이름과 촬영 정보는 공개되지 않아요.'**
  String get postcardComposePrivacyTitle;

  /// No description provided for @postcardComposeTo.
  ///
  /// In ko, this message translates to:
  /// **'낯선 이에게'**
  String get postcardComposeTo;

  /// No description provided for @postcardDetailLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'엽서를 불러오지 못했어요.'**
  String get postcardDetailLoadFailed;

  /// No description provided for @postcardDetailManageTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 엽서 관리'**
  String get postcardDetailManageTitle;

  /// No description provided for @postcardDetailNotFound.
  ///
  /// In ko, this message translates to:
  /// **'엽서를 찾지 못했어요.'**
  String get postcardDetailNotFound;

  /// No description provided for @postcardDetailRecheckReply.
  ///
  /// In ko, this message translates to:
  /// **'답장 가능 여부 다시 확인'**
  String get postcardDetailRecheckReply;

  /// No description provided for @postcardDetailReport.
  ///
  /// In ko, this message translates to:
  /// **'이 엽서 신고'**
  String get postcardDetailReport;

  /// No description provided for @postcardDetailReportDescription.
  ///
  /// In ko, this message translates to:
  /// **'신고 사유를 고르고 접수해요.'**
  String get postcardDetailReportDescription;

  /// No description provided for @postcardDetailRetryMarkRead.
  ///
  /// In ko, this message translates to:
  /// **'읽음 처리 다시 시도'**
  String get postcardDetailRetryMarkRead;

  /// No description provided for @postcardDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'주고받은 엽서'**
  String get postcardDetailTitle;

  /// No description provided for @postcardDetailViewMoment.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간 보기'**
  String get postcardDetailViewMoment;

  /// No description provided for @postcardDetailWaiting.
  ///
  /// In ko, this message translates to:
  /// **'상대의 엽서를 기다리고 있어요.'**
  String get postcardDetailWaiting;

  /// No description provided for @postcardDetailWriteReply.
  ///
  /// In ko, this message translates to:
  /// **'답장 쓰기'**
  String get postcardDetailWriteReply;

  /// No description provided for @postcardEmptyAction.
  ///
  /// In ko, this message translates to:
  /// **'순간들 보러 가기'**
  String get postcardEmptyAction;

  /// No description provided for @postcardEmptyDetail.
  ///
  /// In ko, this message translates to:
  /// **'닮은 순간을 발견하면 낯선 이에게 엽서를 쓸 수 있어요.'**
  String get postcardEmptyDetail;

  /// No description provided for @postcardEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 주고받은 엽서가\n없어요'**
  String get postcardEmptyTitle;

  /// No description provided for @postcardEnvelopeOpen.
  ///
  /// In ko, this message translates to:
  /// **'엽서 열기'**
  String get postcardEnvelopeOpen;

  /// No description provided for @postcardLanguageEn.
  ///
  /// In ko, this message translates to:
  /// **'영어'**
  String get postcardLanguageEn;

  /// No description provided for @postcardLanguageJa.
  ///
  /// In ko, this message translates to:
  /// **'일본어'**
  String get postcardLanguageJa;

  /// No description provided for @postcardLanguageKo.
  ///
  /// In ko, this message translates to:
  /// **'한국어'**
  String get postcardLanguageKo;

  /// No description provided for @postcardListInvalidNextPage.
  ///
  /// In ko, this message translates to:
  /// **'엽서 목록의 다음 페이지가 올바르지 않습니다.'**
  String get postcardListInvalidNextPage;

  /// No description provided for @postcardLoadEarlier.
  ///
  /// In ko, this message translates to:
  /// **'이전 엽서 더 보기'**
  String get postcardLoadEarlier;

  /// No description provided for @postcardLoadingMore.
  ///
  /// In ko, this message translates to:
  /// **'엽서를 불러오는 중…'**
  String get postcardLoadingMore;

  /// No description provided for @postcardNewArrivalCaption.
  ///
  /// In ko, this message translates to:
  /// **'새 엽서 도착 · {date}'**
  String postcardNewArrivalCaption(String date);

  /// No description provided for @postcardNewBadge.
  ///
  /// In ko, this message translates to:
  /// **'새 엽서'**
  String get postcardNewBadge;

  /// No description provided for @postcardOpenSealAction.
  ///
  /// In ko, this message translates to:
  /// **'봉인을 뜯어 엽서 열기'**
  String get postcardOpenSealAction;

  /// No description provided for @postcardOpenSealHint.
  ///
  /// In ko, this message translates to:
  /// **'봉인을 누르면 엽서가 열려요.'**
  String get postcardOpenSealHint;

  /// No description provided for @postcardOriginal.
  ///
  /// In ko, this message translates to:
  /// **'원문'**
  String get postcardOriginal;

  /// No description provided for @postcardQuietAction.
  ///
  /// In ko, this message translates to:
  /// **'지난 엽서 다시 보기'**
  String get postcardQuietAction;

  /// No description provided for @postcardQuietReplyCount.
  ///
  /// In ko, this message translates to:
  /// **'답장할 차례인 엽서가 {count}장 있어요.'**
  String postcardQuietReplyCount(int count);

  /// No description provided for @postcardQuietTitle.
  ///
  /// In ko, this message translates to:
  /// **'새로 도착한 엽서가\n없어요'**
  String get postcardQuietTitle;

  /// No description provided for @postcardQuietWaitingDetail.
  ///
  /// In ko, this message translates to:
  /// **'답장이 오면 여기에서 봉인을 뜯을 수 있어요.'**
  String get postcardQuietWaitingDetail;

  /// No description provided for @postcardResponseEmpty.
  ///
  /// In ko, this message translates to:
  /// **'엽서 응답이 비어 있습니다.'**
  String get postcardResponseEmpty;

  /// No description provided for @postcardResponseInvalidFormat.
  ///
  /// In ko, this message translates to:
  /// **'엽서 응답 형식이 올바르지 않습니다.'**
  String get postcardResponseInvalidFormat;

  /// No description provided for @postcardRetryFailedLoad.
  ///
  /// In ko, this message translates to:
  /// **'불러오지 못한 엽서 다시 시도'**
  String get postcardRetryFailedLoad;

  /// No description provided for @postcardSentDetail.
  ///
  /// In ko, this message translates to:
  /// **'다음 엽서는 상대가 보낼 차례예요.'**
  String get postcardSentDetail;

  /// No description provided for @postcardSentTitle.
  ///
  /// In ko, this message translates to:
  /// **'엽서를 건넸어요'**
  String get postcardSentTitle;

  /// No description provided for @postcardShowOriginal.
  ///
  /// In ko, this message translates to:
  /// **'원문 보기'**
  String get postcardShowOriginal;

  /// No description provided for @postcardShowTranslation.
  ///
  /// In ko, this message translates to:
  /// **'번역 보기'**
  String get postcardShowTranslation;

  /// No description provided for @postcardThreadPartnerName.
  ///
  /// In ko, this message translates to:
  /// **'{name} 님'**
  String postcardThreadPartnerName(String name);

  /// No description provided for @postcardTranslated.
  ///
  /// In ko, this message translates to:
  /// **'번역됨'**
  String get postcardTranslated;

  /// No description provided for @postcardTranslatedFrom.
  ///
  /// In ko, this message translates to:
  /// **'{language}에서 번역됨'**
  String postcardTranslatedFrom(String language);

  /// No description provided for @postcardTranslating.
  ///
  /// In ko, this message translates to:
  /// **'번역하는 중이에요'**
  String get postcardTranslating;

  /// No description provided for @postcardTranslationRecheck.
  ///
  /// In ko, this message translates to:
  /// **'다시 확인하기'**
  String get postcardTranslationRecheck;

  /// No description provided for @postcardTranslationFailed.
  ///
  /// In ko, this message translates to:
  /// **'번역하지 못해 원문으로 보여 드려요'**
  String get postcardTranslationFailed;

  /// No description provided for @postcardViewThread.
  ///
  /// In ko, this message translates to:
  /// **'주고받은 엽서 보기'**
  String get postcardViewThread;

  /// No description provided for @postcardViewThreadDescription.
  ///
  /// In ko, this message translates to:
  /// **'이 사람과 나눈 엽서를 모두 보여 줘요.'**
  String get postcardViewThreadDescription;

  /// No description provided for @postcardWriteErrorAlreadySent.
  ///
  /// In ko, this message translates to:
  /// **'앞서 보낸 엽서가 이미 전해졌어요. 지금 쓴 글은 보내지 않고 남겨 뒀어요.'**
  String get postcardWriteErrorAlreadySent;

  /// No description provided for @postcardWriteErrorConflict.
  ///
  /// In ko, this message translates to:
  /// **'이미 엽서를 보냈거나 처리 중인 요청입니다.'**
  String get postcardWriteErrorConflict;

  /// No description provided for @postcardWriteErrorContent.
  ///
  /// In ko, this message translates to:
  /// **'엽서 내용을 확인해주세요.'**
  String get postcardWriteErrorContent;

  /// No description provided for @postcardWriteErrorForbidden.
  ///
  /// In ko, this message translates to:
  /// **'이 매칭에는 엽서를 보낼 수 없습니다.'**
  String get postcardWriteErrorForbidden;

  /// No description provided for @postcardWriteErrorGeneric.
  ///
  /// In ko, this message translates to:
  /// **'엽서를 보내는 중 오류가 발생했습니다. 다시 시도해주세요.'**
  String get postcardWriteErrorGeneric;

  /// No description provided for @postcardWriteErrorLength.
  ///
  /// In ko, this message translates to:
  /// **'엽서 내용은 1자 이상 200자 이하로 입력해주세요.'**
  String get postcardWriteErrorLength;

  /// No description provided for @postcardWriteErrorMatchNotFound.
  ///
  /// In ko, this message translates to:
  /// **'매칭 정보를 찾을 수 없습니다.'**
  String get postcardWriteErrorMatchNotFound;

  /// No description provided for @postcardWriteSend.
  ///
  /// In ko, this message translates to:
  /// **'이 엽서 보내기'**
  String get postcardWriteSend;

  /// No description provided for @postcardWriteSendShort.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get postcardWriteSendShort;

  /// No description provided for @postcardWriteTranslationHint.
  ///
  /// In ko, this message translates to:
  /// **'상대에게는 {language}로 번역돼 전해져요.'**
  String postcardWriteTranslationHint(String language);

  /// No description provided for @postcardWriteViewSent.
  ///
  /// In ko, this message translates to:
  /// **'보낸 엽서 보기'**
  String get postcardWriteViewSent;

  /// No description provided for @profileAccountDelete.
  ///
  /// In ko, this message translates to:
  /// **'회원 탈퇴'**
  String get profileAccountDelete;

  /// No description provided for @profileAccountDeleteCaption.
  ///
  /// In ko, this message translates to:
  /// **'모든 사진·매칭·엽서가 영구적으로 삭제되고 복구할 수 없어요.'**
  String get profileAccountDeleteCaption;

  /// No description provided for @profileAccountDeleteConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'모든 사진·매칭·엽서가 영구적으로 삭제되며 복구할 수 없어요.'**
  String get profileAccountDeleteConfirmMessage;

  /// No description provided for @profileAccountDeleteConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'정말 탈퇴할까요?'**
  String get profileAccountDeleteConfirmTitle;

  /// No description provided for @profileAccountDeleteFailed.
  ///
  /// In ko, this message translates to:
  /// **'회원 탈퇴에 실패했어요. 다시 시도해 주세요.'**
  String get profileAccountDeleteFailed;

  /// No description provided for @profileAccountDeleting.
  ///
  /// In ko, this message translates to:
  /// **'탈퇴 처리 중...'**
  String get profileAccountDeleting;

  /// No description provided for @profileAccountLoggingOut.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃 중...'**
  String get profileAccountLoggingOut;

  /// No description provided for @profileAccountLoginInfoLoadFailedRetry.
  ///
  /// In ko, this message translates to:
  /// **'로그인 정보를 불러오지 못했어요. 다시 시도'**
  String get profileAccountLoginInfoLoadFailedRetry;

  /// No description provided for @profileAccountLoginInfoSection.
  ///
  /// In ko, this message translates to:
  /// **'로그인 정보'**
  String get profileAccountLoginInfoSection;

  /// No description provided for @profileAccountLogout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get profileAccountLogout;

  /// No description provided for @profileAccountLogoutConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'다시 이용하려면 로그인이 필요해요.'**
  String get profileAccountLogoutConfirmMessage;

  /// No description provided for @profileAccountLogoutConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃할까요?'**
  String get profileAccountLogoutConfirmTitle;

  /// No description provided for @profileAccountLogoutFailed.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃에 실패했어요. 다시 시도해 주세요.'**
  String get profileAccountLogoutFailed;

  /// No description provided for @profileAccountManageSection.
  ///
  /// In ko, this message translates to:
  /// **'계정 관리'**
  String get profileAccountManageSection;

  /// No description provided for @profileAccountTitle.
  ///
  /// In ko, this message translates to:
  /// **'계정'**
  String get profileAccountTitle;

  /// No description provided for @profileAppInfoContact.
  ///
  /// In ko, this message translates to:
  /// **'문의하기'**
  String get profileAppInfoContact;

  /// No description provided for @profileAppInfoContactSubject.
  ///
  /// In ko, this message translates to:
  /// **'[DALM 문의]'**
  String get profileAppInfoContactSubject;

  /// No description provided for @profileAppInfoPrivacyPolicyOpenFailed.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리방침을 열지 못했어요.'**
  String get profileAppInfoPrivacyPolicyOpenFailed;

  /// No description provided for @profileAppInfoTerms.
  ///
  /// In ko, this message translates to:
  /// **'이용약관'**
  String get profileAppInfoTerms;

  /// No description provided for @profileAppInfoTermsOpenFailed.
  ///
  /// In ko, this message translates to:
  /// **'이용약관을 열지 못했어요.'**
  String get profileAppInfoTermsOpenFailed;

  /// No description provided for @profileAppInfoTitle.
  ///
  /// In ko, this message translates to:
  /// **'앱 정보'**
  String get profileAppInfoTitle;

  /// No description provided for @profileAppInfoVersion.
  ///
  /// In ko, this message translates to:
  /// **'버전 {version}'**
  String profileAppInfoVersion(String version);

  /// No description provided for @profileAppInfoVersionFailed.
  ///
  /// In ko, this message translates to:
  /// **'버전을 확인하지 못했어요.'**
  String get profileAppInfoVersionFailed;

  /// No description provided for @profileAppInfoVersionLabel.
  ///
  /// In ko, this message translates to:
  /// **'앱 버전'**
  String get profileAppInfoVersionLabel;

  /// No description provided for @profileAppInfoVersionLoading.
  ///
  /// In ko, this message translates to:
  /// **'버전 확인 중...'**
  String get profileAppInfoVersionLoading;

  /// No description provided for @profileCalendarDay.
  ///
  /// In ko, this message translates to:
  /// **'{month}월 {day}일'**
  String profileCalendarDay(String month, int day);

  /// No description provided for @profileCalendarDayRecorded.
  ///
  /// In ko, this message translates to:
  /// **'{month}월 {day}일, 기록 있음'**
  String profileCalendarDayRecorded(String month, int day);

  /// No description provided for @profileCalendarRecordedDays.
  ///
  /// In ko, this message translates to:
  /// **'{month}월 중 {days}일 기록했어요'**
  String profileCalendarRecordedDays(String month, int days);

  /// No description provided for @profileCalendarReload.
  ///
  /// In ko, this message translates to:
  /// **'달력 다시 불러오기'**
  String get profileCalendarReload;

  /// No description provided for @profileCalendarTitle.
  ///
  /// In ko, this message translates to:
  /// **'기록 달력'**
  String get profileCalendarTitle;

  /// No description provided for @profileErrorInvalidLoginProviderResponse.
  ///
  /// In ko, this message translates to:
  /// **'로그인 제공자 응답 형식이 올바르지 않습니다.'**
  String get profileErrorInvalidLoginProviderResponse;

  /// No description provided for @profileErrorInvalidProfileResponse.
  ///
  /// In ko, this message translates to:
  /// **'프로필 응답 형식이 올바르지 않습니다.'**
  String get profileErrorInvalidProfileResponse;

  /// No description provided for @profileErrorInvalidStats.
  ///
  /// In ko, this message translates to:
  /// **'프로필 통계 형식이 올바르지 않습니다.'**
  String get profileErrorInvalidStats;

  /// No description provided for @profileErrorLoginProviderLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'로그인 제공자를 불러오지 못했습니다.'**
  String get profileErrorLoginProviderLoadFailed;

  /// No description provided for @profileErrorProfileLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'프로필을 불러오지 못했습니다.'**
  String get profileErrorProfileLoadFailed;

  /// No description provided for @profileIdentityFallbackName.
  ///
  /// In ko, this message translates to:
  /// **'나'**
  String get profileIdentityFallbackName;

  /// No description provided for @profileIdentityLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'프로필을 불러오지 못했어요.'**
  String get profileIdentityLoadFailed;

  /// No description provided for @profileIdentityRecordingSince.
  ///
  /// In ko, this message translates to:
  /// **'{year}년 {month}월부터 기록 중'**
  String profileIdentityRecordingSince(int year, String month);

  /// No description provided for @profileLanguageServerNote.
  ///
  /// In ko, this message translates to:
  /// **'서버에서 오는 일부 문구는 한국어로 보일 수 있어요.'**
  String get profileLanguageServerNote;

  /// No description provided for @profileLanguageSystem.
  ///
  /// In ko, this message translates to:
  /// **'기기 설정 따르기'**
  String get profileLanguageSystem;

  /// No description provided for @profileLanguageSystemValue.
  ///
  /// In ko, this message translates to:
  /// **'기기 설정'**
  String get profileLanguageSystemValue;

  /// No description provided for @profileLanguageTitle.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get profileLanguageTitle;

  /// No description provided for @profileLifetimeCount.
  ///
  /// In ko, this message translates to:
  /// **'총 {count}개의 장면을 기록했어요.'**
  String profileLifetimeCount(int count);

  /// No description provided for @profileLifetimeLoading.
  ///
  /// In ko, this message translates to:
  /// **'기록을 불러오고 있어요.'**
  String get profileLifetimeLoading;

  /// No description provided for @profileLifetimeTitle.
  ///
  /// In ko, this message translates to:
  /// **'지금까지의 기록'**
  String get profileLifetimeTitle;

  /// No description provided for @profileLifetimeViewMoments.
  ///
  /// In ko, this message translates to:
  /// **'순간들 보러가기'**
  String get profileLifetimeViewMoments;

  /// No description provided for @profileLoginAppleAccount.
  ///
  /// In ko, this message translates to:
  /// **'Apple 계정'**
  String get profileLoginAppleAccount;

  /// No description provided for @profileLoginConnected.
  ///
  /// In ko, this message translates to:
  /// **'연결됨'**
  String get profileLoginConnected;

  /// No description provided for @profileLoginEmailPrivate.
  ///
  /// In ko, this message translates to:
  /// **'이메일은 공개되지 않아요.'**
  String get profileLoginEmailPrivate;

  /// No description provided for @profileLoginKakaoAccount.
  ///
  /// In ko, this message translates to:
  /// **'카카오 계정'**
  String get profileLoginKakaoAccount;

  /// No description provided for @profileMonthCardEmptyHeadline.
  ///
  /// In ko, this message translates to:
  /// **'남긴 장면이 없어요.'**
  String get profileMonthCardEmptyHeadline;

  /// No description provided for @profileMonthCardPendingDetail.
  ///
  /// In ko, this message translates to:
  /// **'이번 달 사진이 3장 모이면 볼 수 있어요.'**
  String get profileMonthCardPendingDetail;

  /// No description provided for @profileMonthCardPendingHeadline.
  ///
  /// In ko, this message translates to:
  /// **'기록이 쌓이면\n나의 시선을 분석해드려요.'**
  String get profileMonthCardPendingHeadline;

  /// No description provided for @profileMonthCardPhotoCount.
  ///
  /// In ko, this message translates to:
  /// **'사진 {count}장'**
  String profileMonthCardPhotoCount(int count);

  /// No description provided for @profileMonthCardTooFewHeadline.
  ///
  /// In ko, this message translates to:
  /// **'기록이 적어\n시선을 읽지 못했어요.'**
  String get profileMonthCardTooFewHeadline;

  /// No description provided for @profileMonthCardTopDetail.
  ///
  /// In ko, this message translates to:
  /// **'사진 {count}장 · {label} {share}%'**
  String profileMonthCardTopDetail(int count, String label, int share);

  /// No description provided for @profileMonthCardTopHeadline.
  ///
  /// In ko, this message translates to:
  /// **'{label} 장면을\n가장 자주 담았어요.'**
  String profileMonthCardTopHeadline(String label);

  /// No description provided for @profileMonthName.
  ///
  /// In ko, this message translates to:
  /// **'{month}월'**
  String profileMonthName(String month);

  /// No description provided for @profileNotificationBlockedAllow.
  ///
  /// In ko, this message translates to:
  /// **'알림 허용하기'**
  String get profileNotificationBlockedAllow;

  /// No description provided for @profileNotificationBlockedMessage.
  ///
  /// In ko, this message translates to:
  /// **'휴대폰에서 DALM 알림이 허용되지 않아, 아래에서 켜 둔 알림도 오지 않아요.'**
  String get profileNotificationBlockedMessage;

  /// No description provided for @profileNotificationBlockedOpenSettings.
  ///
  /// In ko, this message translates to:
  /// **'설정 열기'**
  String get profileNotificationBlockedOpenSettings;

  /// No description provided for @profileNotificationLoadFailedRetry.
  ///
  /// In ko, this message translates to:
  /// **'알림 설정을 불러오지 못했어요. 다시 시도'**
  String get profileNotificationLoadFailedRetry;

  /// No description provided for @profileNotificationMatchDescription.
  ///
  /// In ko, this message translates to:
  /// **'새로운 매칭이 발견되면 알려드려요.'**
  String get profileNotificationMatchDescription;

  /// No description provided for @profileNotificationMatchTitle.
  ///
  /// In ko, this message translates to:
  /// **'평행한 순간 발견'**
  String get profileNotificationMatchTitle;

  /// No description provided for @profileNotificationPostcardDescription.
  ///
  /// In ko, this message translates to:
  /// **'익명 엽서가 도착하면 알려드려요.'**
  String get profileNotificationPostcardDescription;

  /// No description provided for @profileNotificationPostcardTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 엽서 도착'**
  String get profileNotificationPostcardTitle;

  /// No description provided for @profileNotificationSaveFailed.
  ///
  /// In ko, this message translates to:
  /// **'알림 설정을 저장하지 못했어요. 다시 시도해주세요.'**
  String get profileNotificationSaveFailed;

  /// No description provided for @profileNotificationSearchExpiredDescription.
  ///
  /// In ko, this message translates to:
  /// **'매칭 여부와 기록 보관을 알려드려요.'**
  String get profileNotificationSearchExpiredDescription;

  /// No description provided for @profileNotificationSearchExpiredTitle.
  ///
  /// In ko, this message translates to:
  /// **'7일 탐색 종료'**
  String get profileNotificationSearchExpiredTitle;

  /// No description provided for @profileNotificationTimeQuietLabel.
  ///
  /// In ko, this message translates to:
  /// **'방해 금지 시간'**
  String get profileNotificationTimeQuietLabel;

  /// No description provided for @profileNotificationTimeQuietValue.
  ///
  /// In ko, this message translates to:
  /// **'오후 11:00–오전 8:00'**
  String get profileNotificationTimeQuietValue;

  /// No description provided for @profileNotificationTimeRecordLabel.
  ///
  /// In ko, this message translates to:
  /// **'기록 알림 시간'**
  String get profileNotificationTimeRecordLabel;

  /// No description provided for @profileNotificationTimeRecordValue.
  ///
  /// In ko, this message translates to:
  /// **'오후 9:00'**
  String get profileNotificationTimeRecordValue;

  /// No description provided for @profileNotificationTitle.
  ///
  /// In ko, this message translates to:
  /// **'알림 설정'**
  String get profileNotificationTitle;

  /// No description provided for @profileNotificationValidationDescription.
  ///
  /// In ko, this message translates to:
  /// **'사진 검증이 끝나면 결과를 알려드려요.'**
  String get profileNotificationValidationDescription;

  /// No description provided for @profileNotificationValidationTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 분석 결과'**
  String get profileNotificationValidationTitle;

  /// No description provided for @profilePhotoCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}장'**
  String profilePhotoCount(int count);

  /// No description provided for @profilePhotoCountCompact.
  ///
  /// In ko, this message translates to:
  /// **'{count}장'**
  String profilePhotoCountCompact(int count);

  /// No description provided for @profilePrivacyDataUseDescription.
  ///
  /// In ko, this message translates to:
  /// **'개인을 식별할 수 없도록 처리한 일부 데이터가 서비스 개선에 활용될 수 있어요.'**
  String get profilePrivacyDataUseDescription;

  /// No description provided for @profilePrivacyDataUseHelper.
  ///
  /// In ko, this message translates to:
  /// **'자세한 내용은 개인정보 처리방침에서 확인할 수 있어요.'**
  String get profilePrivacyDataUseHelper;

  /// No description provided for @profilePrivacyDataUseTitle.
  ///
  /// In ko, this message translates to:
  /// **'서비스 개선을 위한 데이터 활용'**
  String get profilePrivacyDataUseTitle;

  /// No description provided for @profilePrivacyExifDescription.
  ///
  /// In ko, this message translates to:
  /// **'날짜·기기·위치가 포함된 EXIF를 공유 전에 제거해요.'**
  String get profilePrivacyExifDescription;

  /// No description provided for @profilePrivacyExifHelper.
  ///
  /// In ko, this message translates to:
  /// **'상대에게는 사진과 익명 번호만 보여요.'**
  String get profilePrivacyExifHelper;

  /// No description provided for @profilePrivacyExifTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 촬영 정보 자동 제거'**
  String get profilePrivacyExifTitle;

  /// No description provided for @profilePrivacyMenuBlockedUsers.
  ///
  /// In ko, this message translates to:
  /// **'차단된 익명 사용자'**
  String get profilePrivacyMenuBlockedUsers;

  /// No description provided for @profilePrivacyMenuBlockedUsersCaption.
  ///
  /// In ko, this message translates to:
  /// **'차단 목록을 확인하고 해제할 수 있어요.'**
  String get profilePrivacyMenuBlockedUsersCaption;

  /// No description provided for @profilePrivacyMenuHiddenPostcards.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 엽서'**
  String get profilePrivacyMenuHiddenPostcards;

  /// No description provided for @profilePrivacyMenuHiddenPostcardsCaption.
  ///
  /// In ko, this message translates to:
  /// **'다시 표시하거나 완전히 삭제할 수 있어요.'**
  String get profilePrivacyMenuHiddenPostcardsCaption;

  /// No description provided for @profilePrivacyMenuReports.
  ///
  /// In ko, this message translates to:
  /// **'신고 내역'**
  String get profilePrivacyMenuReports;

  /// No description provided for @profilePrivacyMenuReportsCaption.
  ///
  /// In ko, this message translates to:
  /// **'처리 상태와 결과를 확인할 수 있어요.'**
  String get profilePrivacyMenuReportsCaption;

  /// No description provided for @profilePrivacyTitle.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 및 안전'**
  String get profilePrivacyTitle;

  /// No description provided for @profileSceneAnalyzedCount.
  ///
  /// In ko, this message translates to:
  /// **'분석한 사진 {count}장'**
  String profileSceneAnalyzedCount(int count);

  /// No description provided for @profileSceneCategoryMood.
  ///
  /// In ko, this message translates to:
  /// **'분위기'**
  String get profileSceneCategoryMood;

  /// No description provided for @profileSceneCategoryObject.
  ///
  /// In ko, this message translates to:
  /// **'사물'**
  String get profileSceneCategoryObject;

  /// No description provided for @profileSceneCategoryScene.
  ///
  /// In ko, this message translates to:
  /// **'장면'**
  String get profileSceneCategoryScene;

  /// No description provided for @profileSceneCellSemantics.
  ///
  /// In ko, this message translates to:
  /// **'{label} {count}장'**
  String profileSceneCellSemantics(String label, int count);

  /// No description provided for @profileSceneEmpty.
  ///
  /// In ko, this message translates to:
  /// **'분석된 이미지 특징이 아직 없어요.'**
  String get profileSceneEmpty;

  /// No description provided for @profileSceneFootnote.
  ///
  /// In ko, this message translates to:
  /// **'매칭에 쓰인 이미지 특징을 달마다 모은 결과예요.'**
  String get profileSceneFootnote;

  /// No description provided for @profileSceneLead.
  ///
  /// In ko, this message translates to:
  /// **'가장 많이 담은 특징은 {label}'**
  String profileSceneLead(String label);

  /// No description provided for @profileSceneLeadSemantics.
  ///
  /// In ko, this message translates to:
  /// **'가장 많이 담은 특징은 {label}, {count}장, 분석한 사진의 {percent}%'**
  String profileSceneLeadSemantics(String label, int count, int percent);

  /// No description provided for @profileSceneLeadWithCategory.
  ///
  /// In ko, this message translates to:
  /// **'가장 많이 담은 특징은 {label} · {category}'**
  String profileSceneLeadWithCategory(String label, String category);

  /// No description provided for @profileSceneShare.
  ///
  /// In ko, this message translates to:
  /// **'분석한 사진의 {percent}%'**
  String profileSceneShare(int percent);

  /// No description provided for @profileSceneTitle.
  ///
  /// In ko, this message translates to:
  /// **'가장 많이 담은 장면'**
  String get profileSceneTitle;

  /// No description provided for @profileStatsFoundMoments.
  ///
  /// In ko, this message translates to:
  /// **'발견한 순간'**
  String get profileStatsFoundMoments;

  /// No description provided for @profileStatsReceivedPostcards.
  ///
  /// In ko, this message translates to:
  /// **'받은 엽서'**
  String get profileStatsReceivedPostcards;

  /// No description provided for @profileStatsRecordedScenes.
  ///
  /// In ko, this message translates to:
  /// **'기록한 장면'**
  String get profileStatsRecordedScenes;

  /// No description provided for @profileTabTitle.
  ///
  /// In ko, this message translates to:
  /// **'마이페이지'**
  String get profileTabTitle;

  /// No description provided for @profileTimeEmpty.
  ///
  /// In ko, this message translates to:
  /// **'기록 없음'**
  String get profileTimeEmpty;

  /// No description provided for @profileTimeMostly.
  ///
  /// In ko, this message translates to:
  /// **'주로 {period, select, morning{아침} afternoon{오후} evening{저녁} night{밤} other{}}에 기록했어요'**
  String profileTimeMostly(String period);

  /// No description provided for @profileTimePeakSemantics.
  ///
  /// In ko, this message translates to:
  /// **'가장 자주 기록한 시간 {hour}시, {count}장'**
  String profileTimePeakSemantics(int hour, int count);

  /// No description provided for @profileTimePeakSentence.
  ///
  /// In ko, this message translates to:
  /// **'{from}시부터 {to}시 사이에 {count}장을 올렸어요.'**
  String profileTimePeakSentence(int from, int to, int count);

  /// No description provided for @profileTimePeriodLabel.
  ///
  /// In ko, this message translates to:
  /// **'{period, select, morning{아침} afternoon{오후} evening{저녁} night{밤} other{}}'**
  String profileTimePeriodLabel(String period);

  /// No description provided for @profileTimePeriodRange.
  ///
  /// In ko, this message translates to:
  /// **'{from}–{to}시'**
  String profileTimePeriodRange(String from, String to);

  /// No description provided for @profileTimeTitle.
  ///
  /// In ko, this message translates to:
  /// **'자주 머문 시간'**
  String get profileTimeTitle;

  /// No description provided for @profileVisionHeadlineAnalyzing.
  ///
  /// In ko, this message translates to:
  /// **'이번 달의 기록을\n아직 분석하고 있어요.'**
  String get profileVisionHeadlineAnalyzing;

  /// No description provided for @profileVisionHeadlinePastMonth.
  ///
  /// In ko, this message translates to:
  /// **'{month}월 {count}개의 순간에\n나만의 시선이 담겼어요.'**
  String profileVisionHeadlinePastMonth(String month, int count);

  /// No description provided for @profileVisionHeadlineThisMonth.
  ///
  /// In ko, this message translates to:
  /// **'이번 달 {count}개의 순간에\n나만의 시선이 담겼어요.'**
  String profileVisionHeadlineThisMonth(int count);

  /// No description provided for @profileVisionHeadlineTooFewPast.
  ///
  /// In ko, this message translates to:
  /// **'{month}월에는 기록이 적어\n시선을 읽지 못했어요.'**
  String profileVisionHeadlineTooFewPast(String month);

  /// No description provided for @profileVisionHeroMeta.
  ///
  /// In ko, this message translates to:
  /// **'{year}년 {month}월 · 사진 {count}장'**
  String profileVisionHeroMeta(int year, String month, int count);

  /// No description provided for @profileVisionLoadFailedRetry.
  ///
  /// In ko, this message translates to:
  /// **'월별 시선 요약을 불러오지 못했어요. 다시 시도'**
  String get profileVisionLoadFailedRetry;

  /// No description provided for @profileVisionStatsFoundValue.
  ///
  /// In ko, this message translates to:
  /// **'{count}개'**
  String profileVisionStatsFoundValue(int count);

  /// No description provided for @profileVisionStatsRecordedDaysLabel.
  ///
  /// In ko, this message translates to:
  /// **'기록한 날'**
  String get profileVisionStatsRecordedDaysLabel;

  /// No description provided for @profileVisionStatsRecordedDaysValue.
  ///
  /// In ko, this message translates to:
  /// **'{count}일'**
  String profileVisionStatsRecordedDaysValue(int count);

  /// No description provided for @profileVisionStatsStreakLabel.
  ///
  /// In ko, this message translates to:
  /// **'가장 긴 연속'**
  String get profileVisionStatsStreakLabel;

  /// No description provided for @profileVisionStatsStreakValue.
  ///
  /// In ko, this message translates to:
  /// **'{count}일'**
  String profileVisionStatsStreakValue(int count);

  /// No description provided for @profileVisionTitleMonth.
  ///
  /// In ko, this message translates to:
  /// **'{month}월의 시선'**
  String profileVisionTitleMonth(String month);

  /// No description provided for @profileVisionTitlePast.
  ///
  /// In ko, this message translates to:
  /// **'지난 시선'**
  String get profileVisionTitlePast;

  /// No description provided for @profileVisionTitleThisMonth.
  ///
  /// In ko, this message translates to:
  /// **'이번 달의 시선'**
  String get profileVisionTitleThisMonth;

  /// No description provided for @profileWeekdayMostOn.
  ///
  /// In ko, this message translates to:
  /// **'{weekday, select, 0{일} 1{월} 2{화} 3{수} 4{목} 5{금} 6{토} other{}}요일에 가장 많이'**
  String profileWeekdayMostOn(String weekday);

  /// No description provided for @profileWeekdaySemantics.
  ///
  /// In ko, this message translates to:
  /// **'요일별 기록: 일 {sun}장, 월 {mon}장, 화 {tue}장, 수 {wed}장, 목 {thu}장, 금 {fri}장, 토 {sat}장'**
  String profileWeekdaySemantics(
    int sun,
    int mon,
    int tue,
    int wed,
    int thu,
    int fri,
    int sat,
  );

  /// No description provided for @profileWeekdayShort.
  ///
  /// In ko, this message translates to:
  /// **'{weekday, select, 0{일} 1{월} 2{화} 3{수} 4{목} 5{금} 6{토} other{}}'**
  String profileWeekdayShort(String weekday);

  /// No description provided for @profileWeekdayTitle.
  ///
  /// In ko, this message translates to:
  /// **'자주 기록한 요일'**
  String get profileWeekdayTitle;

  /// No description provided for @safetyAnonymousUser.
  ///
  /// In ko, this message translates to:
  /// **'익명 사용자'**
  String get safetyAnonymousUser;

  /// No description provided for @safetyBlockDialogConfirm.
  ///
  /// In ko, this message translates to:
  /// **'차단하기'**
  String get safetyBlockDialogConfirm;

  /// No description provided for @safetyBlockDialogMessage.
  ///
  /// In ko, this message translates to:
  /// **'차단하면 서로의 사진이 다시 매칭되지 않으며 주고받은 엽서는 내 화면에서 숨겨져요.'**
  String get safetyBlockDialogMessage;

  /// No description provided for @safetyBlockDialogNoteUnblock.
  ///
  /// In ko, this message translates to:
  /// **'나 › 개인정보 및 안전 › 차단된 익명 사용자에서 해제할 수 있어요.'**
  String get safetyBlockDialogNoteUnblock;

  /// No description provided for @safetyBlockDialogNoteUnknown.
  ///
  /// In ko, this message translates to:
  /// **'상대방은 차단 여부를 알 수 없어요.'**
  String get safetyBlockDialogNoteUnknown;

  /// No description provided for @safetyBlockDialogTitle.
  ///
  /// In ko, this message translates to:
  /// **'상대방을 차단할까요?'**
  String get safetyBlockDialogTitle;

  /// No description provided for @safetyBlockErrorAlreadyBlocked.
  ///
  /// In ko, this message translates to:
  /// **'이미 차단한 사용자입니다.'**
  String get safetyBlockErrorAlreadyBlocked;

  /// No description provided for @safetyBlockErrorCheckUser.
  ///
  /// In ko, this message translates to:
  /// **'차단할 사용자 정보를 확인해주세요.'**
  String get safetyBlockErrorCheckUser;

  /// No description provided for @safetyBlockErrorGeneric.
  ///
  /// In ko, this message translates to:
  /// **'사용자를 차단하지 못했어요.'**
  String get safetyBlockErrorGeneric;

  /// No description provided for @safetyBlockErrorNotAllowed.
  ///
  /// In ko, this message translates to:
  /// **'해당 사용자를 차단할 수 없습니다.'**
  String get safetyBlockErrorNotAllowed;

  /// No description provided for @safetyBlockErrorNotFound.
  ///
  /// In ko, this message translates to:
  /// **'차단할 사용자를 찾을 수 없습니다.'**
  String get safetyBlockErrorNotFound;

  /// No description provided for @safetyBlockedUserBlockedAt.
  ///
  /// In ko, this message translates to:
  /// **'{date} 차단'**
  String safetyBlockedUserBlockedAt(String date);

  /// No description provided for @safetyBlockedUserUnblock.
  ///
  /// In ko, this message translates to:
  /// **'차단 해제'**
  String get safetyBlockedUserUnblock;

  /// No description provided for @safetyBlockedUsersDescription.
  ///
  /// In ko, this message translates to:
  /// **'차단된 사용자와는 사진이 매칭되지 않고 엽서를 주고받을 수 없어요.'**
  String get safetyBlockedUsersDescription;

  /// No description provided for @safetyBlockedUsersEmpty.
  ///
  /// In ko, this message translates to:
  /// **'차단한 사용자가 없어요.'**
  String get safetyBlockedUsersEmpty;

  /// No description provided for @safetyBlockedUsersErrorForbidden.
  ///
  /// In ko, this message translates to:
  /// **'해당 요청을 처리할 권한이 없습니다.'**
  String get safetyBlockedUsersErrorForbidden;

  /// No description provided for @safetyBlockedUsersErrorGeneric.
  ///
  /// In ko, this message translates to:
  /// **'차단 사용자 정보를 처리하는 중 오류가 발생했습니다.'**
  String get safetyBlockedUsersErrorGeneric;

  /// No description provided for @safetyBlockedUsersErrorNotFound.
  ///
  /// In ko, this message translates to:
  /// **'해당 사용자를 찾을 수 없습니다.'**
  String get safetyBlockedUsersErrorNotFound;

  /// No description provided for @safetyBlockedUsersInfoDescription.
  ///
  /// In ko, this message translates to:
  /// **'앞으로 다시 매칭될 수 있지만 이전 사진과 엽서는 자동 복원되지 않아요.'**
  String get safetyBlockedUsersInfoDescription;

  /// No description provided for @safetyBlockedUsersInfoHelper.
  ///
  /// In ko, this message translates to:
  /// **'차단 해제 사실은 상대방에게 알려지지 않아요.'**
  String get safetyBlockedUsersInfoHelper;

  /// No description provided for @safetyBlockedUsersInfoTitle.
  ///
  /// In ko, this message translates to:
  /// **'차단을 해제하면 어떻게 되나요?'**
  String get safetyBlockedUsersInfoTitle;

  /// No description provided for @safetyBlockedUsersTitle.
  ///
  /// In ko, this message translates to:
  /// **'차단된 익명 사용자'**
  String get safetyBlockedUsersTitle;

  /// No description provided for @safetyDateTime.
  ///
  /// In ko, this message translates to:
  /// **'{date} · {time}'**
  String safetyDateTime(String date, String time);

  /// No description provided for @safetyHiddenErrorGeneric.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 항목을 처리하지 못했어요. 다시 시도해주세요.'**
  String get safetyHiddenErrorGeneric;

  /// No description provided for @safetyHiddenErrorMomentPagesRepeated.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 순간 목록의 페이지가 반복됩니다.'**
  String get safetyHiddenErrorMomentPagesRepeated;

  /// No description provided for @safetyHiddenErrorPostcardPagesRepeated.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 엽서 목록의 페이지가 반복됩니다.'**
  String get safetyHiddenErrorPostcardPagesRepeated;

  /// No description provided for @safetyHiddenItemsInfoDescription.
  ///
  /// In ko, this message translates to:
  /// **'상대 사진과 서로의 결과가 발견 목록에 다시 나타나요.'**
  String get safetyHiddenItemsInfoDescription;

  /// No description provided for @safetyHiddenItemsInfoHelper.
  ///
  /// In ko, this message translates to:
  /// **'상대방에게는 아무 알림도 전달되지 않아요.'**
  String get safetyHiddenItemsInfoHelper;

  /// No description provided for @safetyHiddenItemsInfoTitle.
  ///
  /// In ko, this message translates to:
  /// **'다시 표시하면 어떻게 되나요?'**
  String get safetyHiddenItemsInfoTitle;

  /// No description provided for @safetyHiddenItemsTitle.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 항목'**
  String get safetyHiddenItemsTitle;

  /// No description provided for @safetyHiddenMomentUntitled.
  ///
  /// In ko, this message translates to:
  /// **'제목 없는 순간'**
  String get safetyHiddenMomentUntitled;

  /// No description provided for @safetyHiddenMomentsDescription.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 순간은 다른 목록에 나타나지 않으며 언제든 되돌릴 수 있어요.'**
  String get safetyHiddenMomentsDescription;

  /// No description provided for @safetyHiddenMomentsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 순간이 없어요.'**
  String get safetyHiddenMomentsEmpty;

  /// No description provided for @safetyHiddenPostcardDeleteNotice.
  ///
  /// In ko, this message translates to:
  /// **'완전히 삭제하려면 엽서를 다시 표시한 뒤 삭제 메뉴를 이용해주세요.'**
  String get safetyHiddenPostcardDeleteNotice;

  /// No description provided for @safetyHiddenPostcardPhotoLabel.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 엽서의 사진'**
  String get safetyHiddenPostcardPhotoLabel;

  /// No description provided for @safetyHiddenPostcardsDescription.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 엽서는 엽서함에서 보이지 않지만 삭제되지 않아요.'**
  String get safetyHiddenPostcardsDescription;

  /// No description provided for @safetyHiddenPostcardsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 엽서가 없어요.'**
  String get safetyHiddenPostcardsEmpty;

  /// No description provided for @safetyHiddenRestore.
  ///
  /// In ko, this message translates to:
  /// **'다시 표시'**
  String get safetyHiddenRestore;

  /// No description provided for @safetyHiddenTabMoments.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 순간 {count}'**
  String safetyHiddenTabMoments(int count);

  /// No description provided for @safetyHiddenTabPostcards.
  ///
  /// In ko, this message translates to:
  /// **'숨긴 엽서 {count}'**
  String safetyHiddenTabPostcards(int count);

  /// No description provided for @safetyInquiryCopyEmail.
  ///
  /// In ko, this message translates to:
  /// **'이메일 복사'**
  String get safetyInquiryCopyEmail;

  /// No description provided for @safetyInquiryDescription.
  ///
  /// In ko, this message translates to:
  /// **'신고 처리와 관련해 궁금한 점이 있다면 문의해주세요.'**
  String get safetyInquiryDescription;

  /// No description provided for @safetyInquiryEmailAppUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'이메일 앱을 열 수 없어 문의 주소를 복사했어요.'**
  String get safetyInquiryEmailAppUnavailable;

  /// No description provided for @safetyInquiryEmailBody.
  ///
  /// In ko, this message translates to:
  /// **'신고 번호: 신고 {number}\n\n문의 내용을 작성해주세요.'**
  String safetyInquiryEmailBody(String number);

  /// No description provided for @safetyInquiryEmailCopied.
  ///
  /// In ko, this message translates to:
  /// **'문의 이메일 주소를 복사했어요.'**
  String get safetyInquiryEmailCopied;

  /// No description provided for @safetyInquiryEmailLabel.
  ///
  /// In ko, this message translates to:
  /// **'문의 이메일'**
  String get safetyInquiryEmailLabel;

  /// No description provided for @safetyInquiryEmailSubject.
  ///
  /// In ko, this message translates to:
  /// **'[DALM 문의] 신고 내역 관련 문의'**
  String get safetyInquiryEmailSubject;

  /// No description provided for @safetyInquiryOpenEmailApp.
  ///
  /// In ko, this message translates to:
  /// **'이메일 앱 열기'**
  String get safetyInquiryOpenEmailApp;

  /// No description provided for @safetyInquiryReportNumberLabel.
  ///
  /// In ko, this message translates to:
  /// **'신고 번호'**
  String get safetyInquiryReportNumberLabel;

  /// No description provided for @safetyReportCompleteBlockToo.
  ///
  /// In ko, this message translates to:
  /// **'이 사용자도 차단하기'**
  String get safetyReportCompleteBlockToo;

  /// No description provided for @safetyReportCompleteDescription.
  ///
  /// In ko, this message translates to:
  /// **'사진은 바로 숨겨요. 운영팀이 내용을 확인할게요.'**
  String get safetyReportCompleteDescription;

  /// No description provided for @safetyReportCompleteHeadline.
  ///
  /// In ko, this message translates to:
  /// **'신고가 접수됐어요.'**
  String get safetyReportCompleteHeadline;

  /// No description provided for @safetyReportCompleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'신고 완료'**
  String get safetyReportCompleteTitle;

  /// No description provided for @safetyReportDescriptionHint.
  ///
  /// In ko, this message translates to:
  /// **'추가 설명을 입력할 수 있어요. (선택)'**
  String get safetyReportDescriptionHint;

  /// No description provided for @safetyReportDetailFooterBlocked.
  ///
  /// In ko, this message translates to:
  /// **'신고와 함께 상대를 차단했어요.'**
  String get safetyReportDetailFooterBlocked;

  /// No description provided for @safetyReportDetailFooterChecking.
  ///
  /// In ko, this message translates to:
  /// **'접수된 신고 대상을 확인하고 있어요.'**
  String get safetyReportDetailFooterChecking;

  /// No description provided for @safetyReportDetailFooterHidden.
  ///
  /// In ko, this message translates to:
  /// **'신고 후 내 목록에서 숨김 처리됐어요.'**
  String get safetyReportDetailFooterHidden;

  /// No description provided for @safetyReportDetailNoViolationDescription.
  ///
  /// In ko, this message translates to:
  /// **'운영 정책 위반 사항을 확인하지 못했어요.'**
  String get safetyReportDetailNoViolationDescription;

  /// No description provided for @safetyReportDetailNoViolationTitle.
  ///
  /// In ko, this message translates to:
  /// **'신고 검토가 완료됐어요.'**
  String get safetyReportDetailNoViolationTitle;

  /// No description provided for @safetyReportDetailProcessSection.
  ///
  /// In ko, this message translates to:
  /// **'처리 과정'**
  String get safetyReportDetailProcessSection;

  /// No description provided for @safetyReportDetailResolvedDescription.
  ///
  /// In ko, this message translates to:
  /// **'운영 정책을 위반한 대상으로 확인했어요.'**
  String get safetyReportDetailResolvedDescription;

  /// No description provided for @safetyReportDetailResolvedTitlePhoto.
  ///
  /// In ko, this message translates to:
  /// **'신고한 사진에 조치가 완료됐어요.'**
  String get safetyReportDetailResolvedTitlePhoto;

  /// No description provided for @safetyReportDetailResolvedTitlePostcard.
  ///
  /// In ko, this message translates to:
  /// **'신고한 엽서에 조치가 완료됐어요.'**
  String get safetyReportDetailResolvedTitlePostcard;

  /// No description provided for @safetyReportDetailResolvedTitleUnknown.
  ///
  /// In ko, this message translates to:
  /// **'신고 대상에 조치가 완료됐어요.'**
  String get safetyReportDetailResolvedTitleUnknown;

  /// No description provided for @safetyReportDetailResolvedTitleUser.
  ///
  /// In ko, this message translates to:
  /// **'신고한 사용자에 조치가 완료됐어요.'**
  String get safetyReportDetailResolvedTitleUser;

  /// No description provided for @safetyReportDetailReviewingDescription.
  ///
  /// In ko, this message translates to:
  /// **'운영팀에서 신고 내용을 검토하고 있어요.'**
  String get safetyReportDetailReviewingDescription;

  /// No description provided for @safetyReportDetailReviewingTitle.
  ///
  /// In ko, this message translates to:
  /// **'신고 내용을 확인하고 있어요.'**
  String get safetyReportDetailReviewingTitle;

  /// No description provided for @safetyReportDetailStepCurrent.
  ///
  /// In ko, this message translates to:
  /// **'현재 상태'**
  String get safetyReportDetailStepCurrent;

  /// No description provided for @safetyReportDetailStepReceivedDescription.
  ///
  /// In ko, this message translates to:
  /// **'신고 내용을 접수했어요.'**
  String get safetyReportDetailStepReceivedDescription;

  /// No description provided for @safetyReportDetailStepReceivedTitle.
  ///
  /// In ko, this message translates to:
  /// **'신고 접수'**
  String get safetyReportDetailStepReceivedTitle;

  /// No description provided for @safetyReportDetailStepResolvedDescription.
  ///
  /// In ko, this message translates to:
  /// **'신고 대상에 필요한 조치를 완료했어요.'**
  String get safetyReportDetailStepResolvedDescription;

  /// No description provided for @safetyReportDetailTargetSection.
  ///
  /// In ko, this message translates to:
  /// **'신고 대상'**
  String get safetyReportDetailTargetSection;

  /// No description provided for @safetyReportDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'신고 내역 상세'**
  String get safetyReportDetailTitle;

  /// No description provided for @safetyReportDisplayId.
  ///
  /// In ko, this message translates to:
  /// **'신고 {segment}'**
  String safetyReportDisplayId(String segment);

  /// No description provided for @safetyReportErrorCheckContent.
  ///
  /// In ko, this message translates to:
  /// **'신고 내용을 확인해주세요.'**
  String get safetyReportErrorCheckContent;

  /// No description provided for @safetyReportErrorDetailTooLong.
  ///
  /// In ko, this message translates to:
  /// **'추가 설명은 1,000자 이하로 입력해주세요.'**
  String get safetyReportErrorDetailTooLong;

  /// No description provided for @safetyReportErrorDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'이미 접수된 신고입니다.'**
  String get safetyReportErrorDuplicate;

  /// No description provided for @safetyReportErrorGeneric.
  ///
  /// In ko, this message translates to:
  /// **'신고를 접수하는 중 오류가 발생했습니다. 다시 시도해주세요.'**
  String get safetyReportErrorGeneric;

  /// No description provided for @safetyReportErrorNotAllowed.
  ///
  /// In ko, this message translates to:
  /// **'이 대상을 신고할 수 없어요.'**
  String get safetyReportErrorNotAllowed;

  /// No description provided for @safetyReportErrorNotFound.
  ///
  /// In ko, this message translates to:
  /// **'신고 대상을 찾을 수 없어요.'**
  String get safetyReportErrorNotFound;

  /// No description provided for @safetyReportFalseWarning.
  ///
  /// In ko, this message translates to:
  /// **'허위 신고가 반복되면 서비스 이용이 제한될 수 있어요.'**
  String get safetyReportFalseWarning;

  /// No description provided for @safetyReportHelpContact.
  ///
  /// In ko, this message translates to:
  /// **'문의하기'**
  String get safetyReportHelpContact;

  /// No description provided for @safetyReportHelpTitle.
  ///
  /// In ko, this message translates to:
  /// **'추가로 불편한 점이 있나요?'**
  String get safetyReportHelpTitle;

  /// No description provided for @safetyReportHiddenUntilReviewed.
  ///
  /// In ko, this message translates to:
  /// **'신고하면 검토가 끝날 때까지 숨겨져요.'**
  String get safetyReportHiddenUntilReviewed;

  /// No description provided for @safetyReportHistoryCardSemantic.
  ///
  /// In ko, this message translates to:
  /// **'{reason}, {status}'**
  String safetyReportHistoryCardSemantic(String reason, String status);

  /// No description provided for @safetyReportHistoryDescription.
  ///
  /// In ko, this message translates to:
  /// **'사진과 엽서는 신고 즉시 숨겨지고 처리 결과를 알림으로 알려드려요.'**
  String get safetyReportHistoryDescription;

  /// No description provided for @safetyReportHistoryEmpty.
  ///
  /// In ko, this message translates to:
  /// **'접수한 신고가 없어요.'**
  String get safetyReportHistoryEmpty;

  /// No description provided for @safetyReportHistoryErrorCheckInfo.
  ///
  /// In ko, this message translates to:
  /// **'신고 정보를 확인해주세요.'**
  String get safetyReportHistoryErrorCheckInfo;

  /// No description provided for @safetyReportHistoryErrorForbidden.
  ///
  /// In ko, this message translates to:
  /// **'신고 내역을 확인할 권한이 없습니다.'**
  String get safetyReportHistoryErrorForbidden;

  /// No description provided for @safetyReportHistoryErrorGeneric.
  ///
  /// In ko, this message translates to:
  /// **'신고 내역을 처리하는 중 오류가 발생했습니다.'**
  String get safetyReportHistoryErrorGeneric;

  /// No description provided for @safetyReportHistoryErrorNotFound.
  ///
  /// In ko, this message translates to:
  /// **'신고 내역을 찾을 수 없습니다.'**
  String get safetyReportHistoryErrorNotFound;

  /// No description provided for @safetyReportHistoryHiddenLabel.
  ///
  /// In ko, this message translates to:
  /// **'숨김 처리'**
  String get safetyReportHistoryHiddenLabel;

  /// No description provided for @safetyReportHistoryMeta.
  ///
  /// In ko, this message translates to:
  /// **'{id} · {date} 접수'**
  String safetyReportHistoryMeta(String id, String date);

  /// No description provided for @safetyReportHistoryTitle.
  ///
  /// In ko, this message translates to:
  /// **'신고 내역'**
  String get safetyReportHistoryTitle;

  /// No description provided for @safetyReportPhotoOwner.
  ///
  /// In ko, this message translates to:
  /// **'{name}의 사진'**
  String safetyReportPhotoOwner(String name);

  /// No description provided for @safetyReportPhotoSemantic.
  ///
  /// In ko, this message translates to:
  /// **'신고 대상 사진'**
  String get safetyReportPhotoSemantic;

  /// No description provided for @safetyReportProcessingTimeDefault.
  ///
  /// In ko, this message translates to:
  /// **'최대 24시간'**
  String get safetyReportProcessingTimeDefault;

  /// No description provided for @safetyReportQuestion.
  ///
  /// In ko, this message translates to:
  /// **'어떤 문제가 있었나요?'**
  String get safetyReportQuestion;

  /// No description provided for @safetyReportQuestionHint.
  ///
  /// In ko, this message translates to:
  /// **'가장 가까운 사유 하나를 선택해주세요.'**
  String get safetyReportQuestionHint;

  /// No description provided for @safetyReportReasonAdvertisement.
  ///
  /// In ko, this message translates to:
  /// **'광고 또는 외부 연락처 유도'**
  String get safetyReportReasonAdvertisement;

  /// No description provided for @safetyReportReasonHateOrDiscrimination.
  ///
  /// In ko, this message translates to:
  /// **'혐오 또는 차별적 내용'**
  String get safetyReportReasonHateOrDiscrimination;

  /// No description provided for @safetyReportReasonImpersonation.
  ///
  /// In ko, this message translates to:
  /// **'타인의 사진 도용'**
  String get safetyReportReasonImpersonation;

  /// No description provided for @safetyReportReasonInappropriatePhoto.
  ///
  /// In ko, this message translates to:
  /// **'불쾌하거나 부적절한 사진'**
  String get safetyReportReasonInappropriatePhoto;

  /// No description provided for @safetyReportReasonOffensivePostcard.
  ///
  /// In ko, this message translates to:
  /// **'불쾌하거나 부적절한 엽서'**
  String get safetyReportReasonOffensivePostcard;

  /// No description provided for @safetyReportReasonOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get safetyReportReasonOther;

  /// No description provided for @safetyReportReasonPersonalInformation.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 노출'**
  String get safetyReportReasonPersonalInformation;

  /// No description provided for @safetyReportReasonSexualOrViolent.
  ///
  /// In ko, this message translates to:
  /// **'선정적이거나 폭력적인 내용'**
  String get safetyReportReasonSexualOrViolent;

  /// No description provided for @safetyReportReasonUnknown.
  ///
  /// In ko, this message translates to:
  /// **'신고 사유 확인 중'**
  String get safetyReportReasonUnknown;

  /// No description provided for @safetyReportReporterPrivate.
  ///
  /// In ko, this message translates to:
  /// **'상대에게 신고자 정보는 공개되지 않아요.'**
  String get safetyReportReporterPrivate;

  /// No description provided for @safetyReportResultEstimateLabel.
  ///
  /// In ko, this message translates to:
  /// **'처리 예상'**
  String get safetyReportResultEstimateLabel;

  /// No description provided for @safetyReportResultNotice.
  ///
  /// In ko, this message translates to:
  /// **'검토 결과는 알림으로 알려드릴게요.'**
  String get safetyReportResultNotice;

  /// No description provided for @safetyReportResultNumberLabel.
  ///
  /// In ko, this message translates to:
  /// **'접수 번호'**
  String get safetyReportResultNumberLabel;

  /// No description provided for @safetyReportStatusNoViolation.
  ///
  /// In ko, this message translates to:
  /// **'위반 없음'**
  String get safetyReportStatusNoViolation;

  /// No description provided for @safetyReportStatusResolved.
  ///
  /// In ko, this message translates to:
  /// **'조치 완료'**
  String get safetyReportStatusResolved;

  /// No description provided for @safetyReportStatusReviewing.
  ///
  /// In ko, this message translates to:
  /// **'검토 중'**
  String get safetyReportStatusReviewing;

  /// No description provided for @safetyReportSubmit.
  ///
  /// In ko, this message translates to:
  /// **'신고 접수하기'**
  String get safetyReportSubmit;

  /// No description provided for @safetyReportTargetPhoto.
  ///
  /// In ko, this message translates to:
  /// **'신고한 사진'**
  String get safetyReportTargetPhoto;

  /// No description provided for @safetyReportTargetPostcard.
  ///
  /// In ko, this message translates to:
  /// **'신고한 엽서'**
  String get safetyReportTargetPostcard;

  /// No description provided for @safetyReportTargetUnknown.
  ///
  /// In ko, this message translates to:
  /// **'신고 대상'**
  String get safetyReportTargetUnknown;

  /// No description provided for @safetyReportTargetUser.
  ///
  /// In ko, this message translates to:
  /// **'신고한 사용자'**
  String get safetyReportTargetUser;

  /// No description provided for @safetyReportTitlePhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 신고'**
  String get safetyReportTitlePhoto;

  /// No description provided for @safetyReportTitlePostcard.
  ///
  /// In ko, this message translates to:
  /// **'엽서 신고'**
  String get safetyReportTitlePostcard;

  /// No description provided for @safetyReportTitleUser.
  ///
  /// In ko, this message translates to:
  /// **'사용자 신고'**
  String get safetyReportTitleUser;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
