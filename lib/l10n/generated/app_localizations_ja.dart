// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get authLoginAccountRestricted => 'このアカウントは現在ご利用が制限されています。';

  @override
  String get authLoginAccountWithdrawn => 'このアカウントは退会済みです。';

  @override
  String get authLoginAgreeAndLogin => '同意してログイン';

  @override
  String get authLoginAppleAuthFailed => 'Appleの認証に失敗しました。もう一度お試しください。';

  @override
  String get authLoginAppleButton => 'Appleでサインイン';

  @override
  String get authLoginAppleFailed => 'Appleでのサインインに失敗しました。もう一度お試しください。';

  @override
  String get authLoginAppleTemporarilyUnavailable =>
      'Appleでのサインインにつながりにくくなっています。しばらくしてからもう一度お試しください。';

  @override
  String get authLoginAppleUnavailable => '現在、Appleでのサインインはご利用いただけません。';

  @override
  String get authLoginConsentAge => '【必須】満14歳以上です';

  @override
  String get authLoginConsentGemini =>
      '【必須】AIによるタイトルとマッチの説明を作るために、写真をGoogle Geminiへ送ることに同意します';

  @override
  String get authLoginConsentGeminiReference => 'プライバシーポリシー 第6〜8章';

  @override
  String get authLoginConsentPrivacy => '【必須】プライバシーポリシーに基づく個人情報の収集・利用に同意します';

  @override
  String authLoginConsentSentence(String terms, String privacy) {
    return 'ログインの前に、DALMの$termsと\n$privacyをご確認ください。';
  }

  @override
  String get authLoginConsentSheetMessage => 'ログインの前に、利用規約とプライバシーポリシーをご確認ください。';

  @override
  String get authLoginConsentSheetTitle => 'サービス利用への同意';

  @override
  String get authLoginConsentTerms => '【必須】サービス利用規約に同意します';

  @override
  String get authLoginFailed => 'ログインに失敗しました。';

  @override
  String get authLoginHeadline => 'あなたの一日が\n誰かと並ぶ準備を。';

  @override
  String get authLoginInvalidResponse => 'ログイン応答の形式が正しくありません。';

  @override
  String get authLoginKakaoButton => 'カカオでログイン';

  @override
  String get authLoginKakaoFailed => 'カカオでのログインに失敗しました。もう一度お試しください。';

  @override
  String get authLoginLinkOpenFailed => 'ページを開けませんでした。';

  @override
  String authLoginOpenLink(String label) {
    return '$labelを開く';
  }

  @override
  String get authLoginPhotoLabelWithinSevenDays => '7日以内に';

  @override
  String get authLoginTermsOfService => 'サービス利用規約';

  @override
  String get authSessionExpired => 'ログインの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get commonBack => '戻る';

  @override
  String get commonBackToMoments => '「瞬間」に戻る';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get commonChooseAnotherPhoto => '別の写真を選ぶ';

  @override
  String get commonClose => '閉じる';

  @override
  String get commonComposition => '構図';

  @override
  String get commonConfirm => 'OK';

  @override
  String commonDaysLeft(int days) {
    return 'あと$days日';
  }

  @override
  String get commonEmptyServerResponse => 'サーバーの応答が空です。';

  @override
  String get commonFoundMoment => '似た瞬間を見つけました。';

  @override
  String get commonInvalidServerData => 'サーバーの応答の形式が正しくありません。';

  @override
  String get commonMore => 'その他';

  @override
  String get commonMyScene => 'わたしの場面';

  @override
  String get commonPhotoCheckFailed => '写真を確認できませんでした';

  @override
  String get commonPhotoLoadFailed => '写真を読み込めませんでした';

  @override
  String get commonPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get commonReceivedPostcard => '届いたポストカード';

  @override
  String get commonRefreshFailed => '更新できませんでした。';

  @override
  String get commonReportAlsoBlocks => '通報が受け付けられると、相手もあわせてブロックされます。';

  @override
  String get commonRetry => 'もう一度試す';

  @override
  String get commonSearching => '探索中';

  @override
  String get commonSearchingForMoment => '似た瞬間を探して';

  @override
  String get commonSeeAll => 'すべて見る';

  @override
  String get commonSelected => '選択中';

  @override
  String get commonSentPostcard => '送ったポストカード';

  @override
  String get commonStrangerScene => '見知らぬ人の場面';

  @override
  String get commonToday => '今日';

  @override
  String get commonTodaysPhoto => '今日の写真';

  @override
  String get commonTodaysRecord => '今日の記録';

  @override
  String get commonWritePostcard => 'ポストカードを書く';

  @override
  String get coreAppBarNotifications => '通知';

  @override
  String get coreAuthAccessTokenReadFailed => 'アクセストークンを読み取れませんでした。';

  @override
  String get coreAuthRefreshTokenMissing => '保存されたリフレッシュトークンがありません。';

  @override
  String get coreAuthTokenRefreshEmptyResponse => 'トークン再発行の応答が空です。';

  @override
  String get coreAuthTokenRefreshFailed => 'トークンの再発行に失敗しました。';

  @override
  String get coreAuthTokenRefreshInvalidData => 'トークン再発行の応答の形式が正しくありません。';

  @override
  String get coreBootstrapFailed => 'アプリの準備ができませんでした。';

  @override
  String get coreLoading => '読み込み中';

  @override
  String get coreLoadingContent => '読み込み中';

  @override
  String get coreNavMe => 'わたし';

  @override
  String get coreNavMoments => '瞬間';

  @override
  String get coreNavPostcards => 'ポストカード';

  @override
  String get coreNetworkBadCertificate => 'サーバーのセキュリティ証明書を確認できません。';

  @override
  String get coreNetworkCancelled => 'リクエストがキャンセルされました。';

  @override
  String get coreNetworkConnectionError => 'ネットワーク接続をご確認ください。';

  @override
  String get coreNetworkConnectionTimeout => 'サーバーへの接続がタイムアウトしました。';

  @override
  String get coreNetworkReceiveTimeout => 'サーバーからの応答がタイムアウトしました。';

  @override
  String get coreNetworkRequestFailed => 'サーバーへのリクエストに失敗しました。';

  @override
  String get coreNetworkSendTimeout => 'リクエストの送信がタイムアウトしました。';

  @override
  String get coreNetworkTransformTimeout => '応答データの処理がタイムアウトしました。';

  @override
  String get coreNetworkUnknownError => '不明なエラーが発生しました。';

  @override
  String get corePhotoLoading => '写真を読み込み中';

  @override
  String get corePhotoPairHiddenLabel => 'まだ隠れている\n見知らぬ人の場面';

  @override
  String coreProgressDayLabel(int day) {
    return '$day日目';
  }

  @override
  String coreProgressDayLabelEnded(int day) {
    return '$day日目 · 終了';
  }

  @override
  String dateDaysAgo(int days) {
    return '$days日前';
  }

  @override
  String dateMonthDay(String month, int day) {
    return '$month月$day日';
  }

  @override
  String dateYearMonth(int year, String month) {
    return '$year年$month月';
  }

  @override
  String dateYearMonthDay(int year, String month, int day) {
    return '$year年$month月$day日';
  }

  @override
  String get dateYesterday => '昨日';

  @override
  String get homeAccordionHintDetail => '詳細を見る';

  @override
  String get homeAccordionHintEnlarge => '大きく見る';

  @override
  String get homeAccordionHintExpand => '広げる';

  @override
  String get homeDataLoadFailed => 'ホームのデータを読み込めませんでした。';

  @override
  String get homeEmptySearchingBody => '写真を残すと、似た場面を7日間探します。';

  @override
  String get homeEmptySearchingTitle => 'まだ探している似た瞬間はありません。';

  @override
  String get homeLoadFailed => 'ホームの情報を読み込めませんでした。';

  @override
  String homeMomentStamp(String date, int day) {
    return '$date  ·  $day日目';
  }

  @override
  String get homeNotificationsTooltip => '通知';

  @override
  String get homeNotificationsUnreadTooltip => '未読の通知';

  @override
  String get homeOpenSimilarMoment => '似た瞬間を開く';

  @override
  String homeRecentMatchFoundStamp(String when) {
    return '$when · 似た瞬間を発見';
  }

  @override
  String homeRecentMatchNewCount(int count) {
    return '$count件の新しい発見';
  }

  @override
  String get homeRecentMatchSectionLabel => '最近のマッチ';

  @override
  String homeRecentMatchSemantics(String title) {
    return '$title、似た瞬間を開く';
  }

  @override
  String homeSearchingCardDaySemantics(int day) {
    return '探索$day日目';
  }

  @override
  String get homeSearchingMomentsTitle => '探索中の瞬間';

  @override
  String homeSearchingSectionCount(int count) {
    return '$count件';
  }

  @override
  String get homeSearchingSectionTitle => '平行する瞬間を探しています';

  @override
  String get homeSectionLoadFailed => '読み込めませんでした。';

  @override
  String get homeTodayAnalyzing => '写真を分析中';

  @override
  String get homeTodayCannotRegister => '今は写真を登録できません。';

  @override
  String get homeTodayChooseAnother => '別の写真を選んでください。';

  @override
  String get homeTodayLoadFailed => '今日の写真を読み込めません。';

  @override
  String get homeTodayMatchedTitle => '似た瞬間を見つけました';

  @override
  String get homeTodayPrompt => '今日はどんな場面を\n残したいですか？';

  @override
  String get homeTodayRejectedTitle => 'この場面は残しにくいです';

  @override
  String get homeTodayRetryLater => 'しばらくしてから、もう一度登録してください。';

  @override
  String get homeTodayReupload => '写真をもう一度登録する';

  @override
  String get homeTodaySearchingTitle => '今日の場面を残しました';

  @override
  String homeTodayStamp(String date) {
    return '今日  ·  $date';
  }

  @override
  String get homeTodayUpload => '今日の写真を登録する';

  @override
  String get homeTodayUploadFailedTitle => '写真を送れませんでした';

  @override
  String get homeTodayUploadRetrying => '接続が不安定なため再送信中';

  @override
  String homeTodayUploading(int percent) {
    return '送信中 $percent%';
  }

  @override
  String get homeTodayUploadingTitle => '今日の場面を送っています';

  @override
  String get homeTodayValidatingTitle => '今日の場面を確認しています';

  @override
  String get homeTodayWhySimilar => '二枚の写真が似ている理由';

  @override
  String get matchDetailExplanationUnavailable => 'マッチした理由はまだ確認できません。';

  @override
  String matchDetailFoundOn(String date) {
    return '発見 · $date';
  }

  @override
  String get matchDetailHeadline => 'それぞれ別の場所で、\n似た瞬間を見ていました';

  @override
  String get matchDetailInvalidData => 'マッチ詳細の応答の形式が正しくありません。';

  @override
  String get matchDetailLoadFailed => '似た瞬間を読み込めませんでした。';

  @override
  String get matchDetailRatePrompt => '二つの場面は似て見えますか？';

  @override
  String get matchDetailSheetTitle => 'この似た瞬間';

  @override
  String get matchDetailTitle => '似た瞬間';

  @override
  String get matchDetailUnavailable => 'マッチの詳細はまだ確認できません。';

  @override
  String get matchEvaluationAnonymousUser => '匿名ユーザー';

  @override
  String get matchEvaluationHideFailed => 'この瞬間を非表示にできませんでした。もう一度お試しください。';

  @override
  String get matchEvaluationLoadFailed => 'マッチ情報を読み込めませんでした。';

  @override
  String get matchEvaluationOptionNotSimilarDescription => '次はこのような結果を避けたいです。';

  @override
  String get matchEvaluationOptionNotSimilarTitle => 'まったく似ていません';

  @override
  String get matchEvaluationOptionSomewhatSimilarDescription =>
      '一部の特徴は似ていると感じます。';

  @override
  String get matchEvaluationOptionSomewhatSimilarTitle => '少し似ています';

  @override
  String get matchEvaluationOptionUnsureDescription => '似ているところを判断しにくいです。';

  @override
  String get matchEvaluationOptionUnsureTitle => 'よくわかりません';

  @override
  String get matchEvaluationOptionVerySimilarDescription =>
      '光・構図・雰囲気がどれも似ています。';

  @override
  String get matchEvaluationOptionVerySimilarTitle => 'とても似ています';

  @override
  String get matchEvaluationPrivateNotice => '評価の内容は相手に公開されません。';

  @override
  String get matchEvaluationPurpose => '評価は、次のマッチをよりよく探すために使われます。';

  @override
  String get matchEvaluationQuestion => '二つの場面はどのくらい似ていますか？';

  @override
  String get matchEvaluationSaveFailed => '評価を保存できませんでした。もう一度お試しください。';

  @override
  String get matchEvaluationSaved => '評価を送りました。';

  @override
  String get matchEvaluationSubmit => '評価を送る';

  @override
  String get matchEvaluationSubmitting => '評価を送信中...';

  @override
  String get matchEvaluationTitle => 'マッチの評価';

  @override
  String get matchManagementBlock => '匿名ユーザーをブロック';

  @override
  String get matchManagementBlockDescription => 'お互いの写真が再びマッチすることはありません。';

  @override
  String get matchManagementHide => 'この瞬間を非表示にする';

  @override
  String get matchManagementHideDescription => '一覧から非表示にします。いつでも再表示できます。';

  @override
  String get matchManagementRate => '似ている度合いを評価する';

  @override
  String get matchManagementReportPhoto => '写真を通報する';

  @override
  String get matchManagementReportPhotoDescription => '問題のある写真と通報の理由を確認します。';

  @override
  String get matchNotFound => 'マッチが見つかりませんでした。';

  @override
  String get matchPhotoInfoInvalid => 'マッチ写真の情報が正しくありません。';

  @override
  String get matchPostcardBlocked => '今はポストカードを送れません';

  @override
  String get matchPostcardWaitingFirstDescription => '先に写真を残した相手が書く番です。';

  @override
  String get matchPostcardWaitingFirstTitle => '相手の一通目を待っています';

  @override
  String get matchPostcardWaitingReplyDescription => '一通届けました。次は相手が送る番です。';

  @override
  String get matchPostcardWaitingReplyTitle => '相手の返事を待っています';

  @override
  String get matchPostcardYourTurn => 'ポストカードを一通届ける番です。';

  @override
  String get matchReportUser => 'ユーザーを通報';

  @override
  String get matchRevealHeadline => '一日のなかに、似た瞬間を見つけました。';

  @override
  String get matchRevealOpen => '似ている理由を見る';

  @override
  String get matchSimilarityColor => '色合い';

  @override
  String get matchSimilarityMood => '雰囲気';

  @override
  String get matchSimilarityObjects => 'もの';

  @override
  String get matchSimilarityScene => '場面';

  @override
  String matchSimilaritySemanticsItem(String label, String value) {
    return '$label $value';
  }

  @override
  String matchSimilaritySemanticsLabel(String summary) {
    return '似ている度合い: $summary';
  }

  @override
  String matchUnsupportedPostcardPermission(String value) {
    return '対応していないポストカード送信状態です: $value';
  }

  @override
  String momentDateWithDay(String date, int day) {
    return '$date · $day日目';
  }

  @override
  String get momentDeleteDialogConfirm => '探索を中止して削除';

  @override
  String get momentDeleteDialogIrreversible => '削除した写真はアプリで元に戻せません。';

  @override
  String get momentDeleteDialogKeep => '探索を続ける';

  @override
  String get momentDeleteDialogMessage => '削除した写真では、似た場面を探さなくなります。';

  @override
  String get momentDeleteDialogNoteNoMatch => 'この場面ではもうマッチしません';

  @override
  String get momentDeleteDialogNoteRemoved => '写真がわたしの瞬間から削除されます';

  @override
  String get momentDeleteDialogNoteSearchStops => 'この写真の探索を中止します';

  @override
  String get momentDeleteDialogTitle => 'この場面の探索を\n中止しますか？';

  @override
  String get momentDeleteFailed => '削除できませんでした。もう一度お試しください。';

  @override
  String get momentDeletePhotoSemantics => '削除する写真';

  @override
  String get momentDeletedBody => '写真を削除し、この写真で\n似た場面を探すことも止めました。';

  @override
  String get momentDeletedHeadline => 'この場面を手放しました。';

  @override
  String get momentDeletedManageTitle => '瞬間の管理';

  @override
  String get momentDeletedNextRecordAvailable => '今日は登録可能';

  @override
  String get momentDeletedNextRecordCheckToday => '今日の画面で確認';

  @override
  String get momentDeletedNextRecordLabel => '次の記録';

  @override
  String get momentDeletedNextRecordUnavailable => '今日は登録不可';

  @override
  String get momentDeletedSearchLabel => '似た場面の探索';

  @override
  String get momentDeletedSelectedPhoto => '選んだ写真';

  @override
  String get momentDeletedStatusDeleted => '削除済み';

  @override
  String get momentDeletedStatusStopped => '中止済み';

  @override
  String momentDetailDateTime(String month, int day, String time) {
    return '$month月$day日 $time';
  }

  @override
  String get momentDetailExpiredArchivedNote => '「瞬間」の「過ぎた瞬間」に保管されました。';

  @override
  String get momentDetailExpiredHeadline => '今回は、平行する瞬間に\n出会えませんでした。';

  @override
  String get momentDetailExpiredProgressSemantics => '7日間の探索が終了、マッチなし';

  @override
  String get momentDetailExpiredStillYours => 'それでも、この場面はあなたの一日として残っています。';

  @override
  String get momentDetailLoadFailed => '瞬間を読み込めませんでした。';

  @override
  String get momentDetailMatchedBody => 'あなたが残した写真が、似た場面とつながりました。';

  @override
  String momentDetailMetaFound(String dateTime) {
    return '$dateTime · 発見';
  }

  @override
  String momentDetailMetaPast(String dateTime) {
    return '$dateTime · 過ぎた瞬間 · 7日間の探索';
  }

  @override
  String momentDetailMetaSearching(String dateTime, int day) {
    return '$dateTime · 探索中 $day日目';
  }

  @override
  String get momentDetailNotFound => 'この瞬間が見つかりません。';

  @override
  String get momentDetailPhotoSemantics => 'わたしが残した写真';

  @override
  String get momentDetailPrivacyNote => '写真の撮影情報は相手に公開されません。';

  @override
  String momentDetailProgressSemantics(int day) {
    return '7日間の探索の$day日目';
  }

  @override
  String get momentDetailRowPeriod => '探索期間';

  @override
  String get momentDetailRowPeriodMatched => 'マッチ完了';

  @override
  String get momentDetailRowPeriodRecent => '直近7日間';

  @override
  String get momentDetailRowResult => '探索の結果';

  @override
  String get momentDetailRowResultUnmatched => 'マッチなし';

  @override
  String get momentDetailRowStatus => '探索の状態';

  @override
  String get momentDetailRowStatusComparing => '構図 · 光 · 雰囲気を比較中';

  @override
  String get momentDetailRowStatusFound => '似た場面を発見';

  @override
  String get momentDetailSearchingHeadline => 'あなたが残した瞬間と\n似た場面を探しています。';

  @override
  String momentDetailSearchingHeadlineTitledEul(String title) {
    return '「$title」に\n似た場面を探しています。';
  }

  @override
  String momentDetailSearchingHeadlineTitledReul(String title) {
    return '「$title」に\n似た場面を探しています。';
  }

  @override
  String get momentDetailTitle => 'わたしの瞬間';

  @override
  String momentExpiredCardDateLabel(String date) {
    return '$date · 7日間の探索';
  }

  @override
  String get momentExpiredCardEnded => '7日間の探索が終了しました。';

  @override
  String get momentExpiredCardFallbackTitle => '過ぎた瞬間';

  @override
  String momentExpiredCardSemantics(String title) {
    return '$title、7日間の探索が終了、場面をもう一度見る';
  }

  @override
  String get momentExpiredCardViewAgain => '場面をもう一度見る';

  @override
  String get momentExpiredListEmptyBody => '探索が終わった写真は\nここに大切に残しておきます。';

  @override
  String get momentExpiredListLoadFailed => '過ぎた瞬間を読み込めませんでした。';

  @override
  String get momentGalleryMatchedFallbackTitle => '似た瞬間';

  @override
  String get momentGalleryPostcardNew => '新しいポストカード';

  @override
  String get momentGalleryPostcardWaiting => '待っています';

  @override
  String get momentGalleryRecordedFallbackTitle => '残した場面';

  @override
  String momentGallerySemantics(String date, String title) {
    return '$date、$title';
  }

  @override
  String momentGallerySemanticsPostcard(
    String date,
    String title,
    String postcard,
  ) {
    return '$date、$title、$postcard';
  }

  @override
  String momentGallerySemanticsSearching(String date, String title, int days) {
    return '$date、$title、あと$days日';
  }

  @override
  String get momentKeptFallbackTitle => '記憶に残した瞬間';

  @override
  String get momentListInvalidData => '瞬間の一覧の応答形式が正しくありません。';

  @override
  String get momentListInvalidNextPage => '瞬間の一覧の次のページの情報が正しくありません。';

  @override
  String get momentListLoadFailed => '瞬間の一覧を読み込めませんでした。';

  @override
  String get momentLoadMore => 'もっと見る';

  @override
  String get momentLoadMoreFailed => '続きの瞬間を読み込めませんでした。';

  @override
  String get momentLoadingMore => '読み込み中…';

  @override
  String get momentManageDeleteDescription => '写真を削除し、この場面の探索を中止します。';

  @override
  String get momentManageDeleteNote => 'マッチした後は、このメニューから写真を削除できません。';

  @override
  String get momentManageDeleteTitle => '探索の中止と写真の削除';

  @override
  String get momentManageNotificationDescription =>
      'すべての瞬間のマッチ・7日間の探索終了の通知に適用されます。';

  @override
  String get momentManageNotificationLoadFailed => '通知設定を読み込めませんでした。';

  @override
  String get momentManageNotificationLoading => '通知設定を読み込み中';

  @override
  String get momentManageNotificationMixed =>
      '現在、二つの通知設定が異なっています。オンにすると両方届きます。';

  @override
  String get momentManageNotificationSaveFailed =>
      '通知設定を保存できませんでした。もう一度お試しください。';

  @override
  String get momentManageNotificationTitle => '探索結果の通知';

  @override
  String get momentManageSheetTitle => '探索中の写真の管理';

  @override
  String get momentManagementInvalidData => '写真の管理の応答形式が正しくありません。';

  @override
  String get momentManagementRequestFailed => '写真の管理のリクエストを処理できませんでした。';

  @override
  String momentMatchedCardDateLabel(String date, String ago) {
    return '$date · $ago';
  }

  @override
  String get momentMatchedCardPostcardBlocked => '今はポストカードを送れません';

  @override
  String get momentMatchedCardPostcardNotSent => 'ポストカードを届けてみましょう';

  @override
  String get momentMatchedCardPostcardReceived => '新しいポストカードが届きました';

  @override
  String get momentMatchedCardPostcardReceivedRead => '届いたポストカードを保管しました';

  @override
  String get momentMatchedCardPostcardSent => 'ポストカードを送りました';

  @override
  String get momentMatchedCardPostcardUnknown => 'ポストカードを確認してみましょう';

  @override
  String get momentMatchedCardPostcardWaiting => '相手のポストカードを待っています';

  @override
  String get momentMatchedCardView => '平行する瞬間を見る';

  @override
  String get momentMatchedDataMissing => 'マッチした瞬間のマッチ情報が不足しています。';

  @override
  String get momentMatchedListEmptyBody => '似た瞬間が見つかったら\nここにまとめてお見せします。';

  @override
  String get momentMatchedListEmptyTitle => '発見した瞬間はありません。';

  @override
  String get momentMatchedListHint => '二つの場面をタップすると、マッチの詳細とポストカードを確認できます。';

  @override
  String get momentMatchedListLoadFailed => '発見した瞬間を読み込めませんでした。';

  @override
  String get momentMonthAll => '全期間';

  @override
  String momentMonthName(String month) {
    return '$month月';
  }

  @override
  String get momentMonthNextYear => '次の年';

  @override
  String get momentMonthPreviousYear => '前の年';

  @override
  String get momentMonthSheetTitle => '期間を選ぶ';

  @override
  String momentMonthYear(int year) {
    return '$year年';
  }

  @override
  String get momentMonthlySummaryInvalidData => '月ごとのまなざしのまとめの応答形式が正しくありません。';

  @override
  String get momentMonthlySummaryLoadFailed => '月ごとのまなざしのまとめを読み込めませんでした。';

  @override
  String get momentPageTitle => '瞬間';

  @override
  String get momentSearchingCardFallbackTitle => '探索中の写真';

  @override
  String momentSearchingCardSemantics(String title, int day, int days) {
    return '$title、$day日目、あと$days日';
  }

  @override
  String get momentSearchingDataMissing => '探索中の瞬間の探索状況の情報が不足しています。';

  @override
  String get momentSearchingListEmptyBody => '今日の写真を残すと\n似た瞬間を探します。';

  @override
  String get momentSearchingListLoadFailed => '探索中の瞬間を読み込めませんでした。';

  @override
  String get momentSectionFound => '発見';

  @override
  String momentSectionFoundCount(int count) {
    return '発見 $count';
  }

  @override
  String get momentSectionFoundEmpty => 'まだ発見した瞬間はありません。';

  @override
  String get momentSectionPast => '過ぎた瞬間';

  @override
  String momentSectionPastCount(int count) {
    return '過ぎた瞬間 $count';
  }

  @override
  String get momentSectionPastEmpty => '過ぎた瞬間はありません。';

  @override
  String momentSectionSearchingCount(int count) {
    return '探索中 $count';
  }

  @override
  String get momentSectionSearchingEmpty => '探索中の瞬間はありません。';

  @override
  String get momentUnmatchedStillYours => 'つながらなかった写真も、あなたの一日として残り続けます。';

  @override
  String momentUnsupportedStatus(String status) {
    return '対応していない瞬間の状態です: $status';
  }

  @override
  String get notificationDataListLoadFailed => '通知一覧を読み込めませんでした。';

  @override
  String get notificationDataMarkReadFailed => '通知を既読にできませんでした。';

  @override
  String get notificationDelete => '削除';

  @override
  String get notificationDeleteAction => '通知を削除';

  @override
  String get notificationDeleteFailed => '通知を削除できませんでした。もう一度お試しください。';

  @override
  String get notificationEmpty => 'まだ届いた通知はありません。';

  @override
  String get notificationEmptyUnread => '新しい通知はすべて確認しました。';

  @override
  String get notificationFilterAll => 'すべて';

  @override
  String get notificationFilterUnread => '未読';

  @override
  String get notificationLoadFailed => '通知を読み込めませんでした。';

  @override
  String get notificationLoadMoreFailed => '続きの通知を読み込めませんでした。';

  @override
  String get notificationMarkAllRead => 'すべて既読';

  @override
  String get notificationMarkAllReadFailed => 'すべての通知を既読にできませんでした。';

  @override
  String get notificationMarkReadFailed => '通知を既読にできませんでした。';

  @override
  String get notificationShowAll => 'すべての通知を見る';

  @override
  String notificationTimeDateAt(String date, String time) {
    return '$date $time';
  }

  @override
  String notificationTimeHoursAgo(int hours) {
    return '$hours時間前';
  }

  @override
  String get notificationTimeJustNow => 'たった今';

  @override
  String notificationTimeMinutesAgo(int minutes) {
    return '$minutes分前';
  }

  @override
  String notificationTimeYesterdayAt(String time) {
    return '昨日 $time';
  }

  @override
  String get notificationTitle => '通知';

  @override
  String get notificationUnreadLabel => '未読';

  @override
  String get onboardingFirstDescription =>
      '上手な写真より、今日心に残った場面を\n気軽に一枚、記録してみましょう。';

  @override
  String get onboardingFirstTitle => '一日に一枚だけ、残します。';

  @override
  String get onboardingNext => '次へ';

  @override
  String get onboardingSecondDescription =>
      '誰かが記録した場面のなかから、\n構図や光、雰囲気の似た一枚と結びます。';

  @override
  String get onboardingSecondTitle => '7日間、似たまなざしを。';

  @override
  String get onboardingSecondWithinSevenDays => '7日以内に';

  @override
  String get onboardingSplashCaption => 'それぞれ違う一日が、\nひととき似ていました。';

  @override
  String get onboardingSplashCheckFailed =>
      'ログイン状態を確認できませんでした。\n接続を確認して、もう一度お試しください。';

  @override
  String get onboardingSplashTagline => '一枚の写真からはじまる偶然';

  @override
  String get onboardingStart => 'DALMをはじめる';

  @override
  String get onboardingThirdDescription =>
      'チャットの代わりに、一度きりの気持ちを\n匿名のポストカードで静かに届けられます。';

  @override
  String get onboardingThirdPostcardSample => '今日のあなたの場面越しに、\nわたしの一日も違って見えた。';

  @override
  String get onboardingThirdTitle => '似た瞬間に、ポストカードを。';

  @override
  String get photoAnalysisContinuesNote => 'アプリを閉じても、登録した写真の分析は続きます。';

  @override
  String get photoAnalysisErrorEmptyResponse => '写真の状態の応答が空でした。';

  @override
  String get photoAnalysisErrorInvalidData => '写真の状態の応答データの形式が正しくありません。';

  @override
  String get photoAnalysisErrorNotReady => '写真の分析結果はまだ準備できていません。';

  @override
  String get photoAnalysisErrorStatusCheckFailed => '写真の状態を確認できませんでした。';

  @override
  String get photoAnalysisErrorUnsupportedStatus => '対応していない写真分析の状態です。';

  @override
  String get photoAnalysisHeadline => '写真の中の光と構図を読み取っています。';

  @override
  String get photoAnalysisImageSemantics => '分析中の今日の場面';

  @override
  String get photoAnalysisSlowNotice => 'いつもより少し時間がかかっています。ホームで待っても大丈夫です。';

  @override
  String get photoAnalysisStatusFailedBody =>
      '写真はすでに受け付けました。\nアップロードし直さず、\n状態だけ確認してください。';

  @override
  String get photoAnalysisStatusFailedHeadline => '写真の状態を確認できませんでした。';

  @override
  String get photoAnalysisStatusRecheck => 'もう一度確認する';

  @override
  String get photoAnalysisStatusTitle => '写真の状態を確認';

  @override
  String get photoAnalysisStatusWaitingBody => '分析の結果は、あとで\n今日の画面から確認できます。';

  @override
  String get photoAnalysisStatusWaitingHeadline => '写真の分析を続けています。';

  @override
  String get photoAnalysisStepLightAndColor => '光と色';

  @override
  String get photoAnalysisStepSafety => '安全確認';

  @override
  String get photoAnalysisStepScene => '場面理解';

  @override
  String get photoAnalysisStepUpload => '送信';

  @override
  String get photoAnalysisSubtitle => 'もう少しで、今日の探索が始まります。';

  @override
  String get photoAnalysisTitle => '場面を読み取り中';

  @override
  String photoAnalysisUploadPercentSemantics(int percent) {
    return '写真を送信中、$percentパーセント';
  }

  @override
  String photoAnalysisUploadRetrying(int attempt, int total) {
    return '接続が不安定なため、もう一度送っています（$attempt/$total）';
  }

  @override
  String get photoAnalysisUploadingHeadline => '写真を送っています。';

  @override
  String photoAnalysisUploadingSubtitle(int percent) {
    return '送信中 $percent% · 送り終わるとすぐに場面を読み始めます。';
  }

  @override
  String get photoAnalysisWaitOnHome => 'ホームで待つ';

  @override
  String get photoBackToTodayScreen => '今日の画面に戻る';

  @override
  String get photoCameraPermissionAllow => 'カメラの使用を許可';

  @override
  String get photoCameraPermissionDeny => '今は許可しない';

  @override
  String get photoCameraPermissionMessage =>
      '今日の写真を撮るために使います。許可なくカメラを起動することはありません。';

  @override
  String get photoCameraPermissionNote => '設定からいつでも変更できます。';

  @override
  String get photoCameraPermissionTitle => 'カメラの使用許可が必要です';

  @override
  String get photoCameraSettingsMessage =>
      'カメラの権限がオフになっています。アプリの設定でカメラの権限をオンにすると撮影できます。';

  @override
  String get photoCameraSettingsOpen => '設定を開く';

  @override
  String get photoCameraSettingsTitle => '設定でカメラを許可してください';

  @override
  String get photoCropExportFailed =>
      '編集した写真を端末に保存できませんでした。空き容量を確認してからもう一度お試しください。';

  @override
  String get photoCropFixedRatio => '固定比率';

  @override
  String get photoCropHint => '指で拡大・移動して、場面を合わせてください。';

  @override
  String get photoCropNext => '次へ';

  @override
  String get photoCropReset => 'リセット';

  @override
  String get photoCropResetTooltip => '写真の位置をリセット';

  @override
  String get photoCropRotate => '回転';

  @override
  String get photoCropRotateTooltip => '写真を90度回転';

  @override
  String get photoCropTitle => '写真を調整';

  @override
  String get photoCropUploading => '写真を登録しています。';

  @override
  String get photoCropUploadingSemantics => '写真を登録中';

  @override
  String get photoRecordHeadline => '今日の場面を残しました。';

  @override
  String get photoRecordImageSemantics => '今日の記録として残した場面';

  @override
  String get photoRecordSubtitle => '似たまなざしが届くまで、ゆっくり待ちましょう。';

  @override
  String get photoRecordViewMyMoment => 'わたしの瞬間を詳しく見る';

  @override
  String get photoRejectedBodyDefault => '確認基準を満たしていませんでした。\n別の写真を選んでください。';

  @override
  String get photoRejectedBodyValidationFailed =>
      '写真は送信されましたが、確認を終えられませんでした。しばらくしてから、今日の画面で同じ写真をもう一度登録してみてください。';

  @override
  String get photoRejectedDeleteFailed => '写真を削除できませんでした。もう一度お試しください。';

  @override
  String get photoRejectedHeadline => '場面を十分に読み取れませんでした。';

  @override
  String get photoRejectedHeadlineValidationFailed => '写真を確認できませんでした。';

  @override
  String get photoRejectedImageNotUploaded => 'この写真は登録されていません。';

  @override
  String get photoRejectedImageSemantics => '確認を通らなかった今日の場面';

  @override
  String get photoRejectedLeaveForLater => '今日はあとで残す';

  @override
  String get photoRejectedNotStoredNote =>
      '受け付けられなかった写真とAIの分析情報は、サーバーに保存されません。';

  @override
  String get photoRejectedRetryLater => 'しばらくしてからもう一度試す';

  @override
  String get photoRejectedTitle => '写真を選び直してください';

  @override
  String get photoRejectedTitleValidationFailed => '写真の確認エラー';

  @override
  String get photoRejectionReasonAdvertisement => '広告のような画像';

  @override
  String get photoRejectionReasonDuplicatePhoto => '重複した写真';

  @override
  String get photoRejectionReasonQrOrBarcode => 'QR・バーコード';

  @override
  String get photoRejectionReasonScreenshot => 'スクリーンショット';

  @override
  String get photoRejectionReasonSensitiveInformation => '個人情報を含む';

  @override
  String get photoRejectionReasonSexualOrViolent => '不適切な内容';

  @override
  String get photoRejectionReasonTextDominant => '文字が多い';

  @override
  String get photoRejectionReasonTooBlurry => '鮮明さが不足';

  @override
  String get photoRejectionReasonTooDark => '光が不足';

  @override
  String get photoRejectionReasonValidationFailed => '一時的な確認エラー';

  @override
  String get photoRejectionReasonsLabel => '確認が難しかった点';

  @override
  String photoSearchCompareNote(int days) {
    return 'アップロードした写真は、$days日以内の写真と比べられます。';
  }

  @override
  String photoSearchDayProgress(int day, int total) {
    return '$day日目 / $total日';
  }

  @override
  String photoSearchDaysLater(int days) {
    return '$days日後';
  }

  @override
  String get photoSearchStartTitle => '平行する瞬間の探索を開始';

  @override
  String photoSearchTimelineSemantics(int total, int day) {
    return '$total日間の探索の$day日目';
  }

  @override
  String get photoUploadAlbumDescription => '最近の写真から一枚を選びます。';

  @override
  String get photoUploadAlbumOpenFailed => 'アルバムを開けませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadAlbumTitle => 'アルバムから選ぶ';

  @override
  String get photoUploadCameraDescription => '目の前の場面を、そのまま残します。';

  @override
  String get photoUploadCameraOpenFailed => 'カメラを開けませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadCameraPermissionCheckFailed =>
      'カメラの権限を確認できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadCameraPermissionRestricted => 'この端末ではカメラの権限を変更できません。';

  @override
  String get photoUploadCameraTitle => 'カメラで撮影する';

  @override
  String get photoUploadErrorRegisterFailed => '写真を登録できませんでした。';

  @override
  String get photoUploadFailureBadCertificate =>
      'サーバーに安全に接続できません。しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadFailureBadRequest =>
      'サーバーが登録のリクエストを受け付けませんでした。写真を選び直してください。';

  @override
  String get photoUploadFailureCancelled => '写真の送信が中断されました。';

  @override
  String get photoUploadFailureConflict =>
      '今はこの写真を登録できません。今日の画面で登録の状態を確認してください。';

  @override
  String get photoUploadFailureConnection =>
      'サーバーに接続できませんでした。Wi-Fiまたはモバイルデータ通信の接続を確認してください。';

  @override
  String get photoUploadFailureConnectionTimeout =>
      'サーバーへの接続がタイムアウトしました。インターネット接続を確認して、しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadFailureContentTypeMismatch =>
      'ファイルの内容と写真の形式が一致しません。別の写真を選んでください。';

  @override
  String get photoUploadFailureDuplicate => 'すでに登録した写真です。別の写真を選んでください。';

  @override
  String photoUploadFailureFileSize(String size) {
    return '写真のサイズ $size';
  }

  @override
  String get photoUploadFailureFileUnreadable =>
      '編集した写真を読み込めませんでした。ギャラリーから写真を選び直してください。';

  @override
  String get photoUploadFailureForbidden => '現在のアカウントでは写真を登録できません。';

  @override
  String get photoUploadFailureHeadlineBlocked => 'この写真は登録できません';

  @override
  String get photoUploadFailureHeadlineRetry => 'まだ送れていません';

  @override
  String get photoUploadFailureImageSemantics => 'アップロードできなかった今日の場面';

  @override
  String get photoUploadFailureInvalidImage => '開けない写真です。別の写真を選んでください。';

  @override
  String get photoUploadFailureInvalidRatio => '写真を4:5の比率に合わせ直してから登録してください。';

  @override
  String get photoUploadFailureLater => 'あとで';

  @override
  String get photoUploadFailureOnboardingRequired => '会員登録を終えると、写真を登録できます。';

  @override
  String get photoUploadFailureResolutionTooSmall =>
      '写真の解像度が低すぎます。より鮮明な元の写真を選んでください。';

  @override
  String get photoUploadFailureResponseTimeout =>
      'サーバーの応答が遅く、登録の結果を確認できませんでした。写真はすでに登録されているかもしれません。';

  @override
  String get photoUploadFailureRetryNote => 'もう一度試すと、まず今日すでに登録されたかを確認します。';

  @override
  String get photoUploadFailureRetryUnconfirmed => 'もう一度試しましたが、登録を確認できませんでした。';

  @override
  String get photoUploadFailureSendTimeout =>
      '写真の送信がタイムアウトしました。通信が安定した場所でもう一度お試しください。';

  @override
  String get photoUploadFailureServerError =>
      'サーバーで写真を処理できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadFailureTitle => '写真の登録';

  @override
  String get photoUploadFailureTodayAlreadyExists =>
      '今日はすでに写真を登録しています。今日の画面で確認してください。';

  @override
  String get photoUploadFailureTodayCheckFailed =>
      '今日すでに登録されたかを確認できなかったため、再送信しませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadFailureTooLarge => '写真のサイズが大きすぎます。もっと小さい写真を選んでください。';

  @override
  String get photoUploadFailureTooManyRequests =>
      'リクエストが集中しています。少し待ってからもう一度お試しください。';

  @override
  String get photoUploadFailureTransformTimeout =>
      'サーバーの応答の処理に時間がかかり、登録できたかどうかを確認できませんでした。';

  @override
  String get photoUploadFailureUnauthorized =>
      'ログインが必要です。もう一度ログインしてから登録してください。';

  @override
  String get photoUploadFailureUnknown =>
      '登録の結果を確認できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get photoUploadFailureUnsupportedFormat =>
      '対応していない写真の形式です。JPEG、PNG、WEBPのいずれかの写真を選んでください。';

  @override
  String get photoUploadLostPhotoRestoreFailed =>
      '選んだ写真を復元できませんでした。もう一度選んでください。';

  @override
  String get photoUploadPlaceholderRatioNote => '4:5の縦長の比率で記録されます。';

  @override
  String get photoUploadPlaceholderSemantics => 'アルバムから写真を選ぶ';

  @override
  String get photoUploadPlaceholderTitle => '写真を一枚';

  @override
  String get photoUploadPrivacyNote => '写真が公開フィードに投稿されることはありません。';

  @override
  String get photoUploadRecoveryLogin => 'もう一度ログインする';

  @override
  String get photoUploadRecoveryRetry => 'もう一度試す';

  @override
  String postcardArchiveSectionReply(int count) {
    return '返事を書く番 $count';
  }

  @override
  String postcardArchiveSectionWaiting(int count) {
    return '返事待ち $count';
  }

  @override
  String get postcardArchiveTitle => 'ポストカード';

  @override
  String postcardArrivedFromScene(String title) {
    return '$titleから\nポストカードが届きました';
  }

  @override
  String postcardArrivedFromSender(String name) {
    return '$nameさんから\nポストカードが届きました';
  }

  @override
  String get postcardComposeHint => '相手に届けたい気持ちを書いてください。';

  @override
  String get postcardComposePrivacyDetail => '送ったあとは、修正や取り消しができません。';

  @override
  String get postcardComposePrivacyTitle => '名前と撮影情報は公開されません。';

  @override
  String get postcardComposeTo => '見知らぬ人へ';

  @override
  String get postcardDetailLoadFailed => 'ポストカードを読み込めませんでした。';

  @override
  String get postcardDetailManageTitle => 'このポストカードの管理';

  @override
  String get postcardDetailNotFound => 'ポストカードが見つかりませんでした。';

  @override
  String get postcardDetailRecheckReply => '返事を書けるかもう一度確認';

  @override
  String get postcardDetailReport => 'このポストカードを通報';

  @override
  String get postcardDetailReportDescription => '通報の理由を選んで送信します。';

  @override
  String get postcardDetailRetryMarkRead => 'もう一度既読にする';

  @override
  String get postcardDetailTitle => '交わしたポストカード';

  @override
  String get postcardDetailViewMoment => '似た瞬間を見る';

  @override
  String get postcardDetailWaiting => '相手のポストカードを待っています。';

  @override
  String get postcardDetailWriteReply => '返事を書く';

  @override
  String get postcardEmptyAction => '瞬間を見に行く';

  @override
  String get postcardEmptyDetail => '似た瞬間を見つけたら、見知らぬ人にポストカードを書けます。';

  @override
  String get postcardEmptyTitle => 'やりとりしたポストカードは\nまだありません';

  @override
  String get postcardEnvelopeOpen => '開く';

  @override
  String get postcardLanguageEn => '英語';

  @override
  String get postcardLanguageJa => '日本語';

  @override
  String get postcardLanguageKo => '韓国語';

  @override
  String get postcardListInvalidNextPage => 'ポストカード一覧の次のページが正しくありません。';

  @override
  String get postcardLoadEarlier => '以前のポストカードをもっと見る';

  @override
  String get postcardLoadingMore => 'ポストカードを読み込んでいます…';

  @override
  String postcardNewArrivalCaption(String date) {
    return '新しいポストカード · $date';
  }

  @override
  String get postcardNewBadge => '新しいポストカード';

  @override
  String get postcardOpenSealAction => '封を切って開く';

  @override
  String get postcardOpenSealHint => '封を押すと、ポストカードが開きます。';

  @override
  String get postcardOriginal => '原文';

  @override
  String get postcardQuietAction => 'これまでのポストカードを見る';

  @override
  String postcardQuietReplyCount(int count) {
    return '返事を書く番のポストカードが$count通あります。';
  }

  @override
  String get postcardQuietTitle => '新しく届いたポストカードは\nありません';

  @override
  String get postcardQuietWaitingDetail => '返事が届いたら、ここで封を切れます。';

  @override
  String get postcardResponseEmpty => 'ポストカードの応答が空です。';

  @override
  String get postcardResponseInvalidFormat => 'ポストカードの応答形式が正しくありません。';

  @override
  String get postcardRetryFailedLoad => 'ポストカードをもう一度読み込む';

  @override
  String get postcardSentDetail => '次は相手が送る番です。';

  @override
  String get postcardSentTitle => 'ポストカードを届けました';

  @override
  String get postcardShowOriginal => '原文を見る';

  @override
  String get postcardShowTranslation => '翻訳を見る';

  @override
  String postcardThreadPartnerName(String name) {
    return '$nameさん';
  }

  @override
  String get postcardTranslated => '翻訳';

  @override
  String postcardTranslatedFrom(String language) {
    return '$languageから翻訳';
  }

  @override
  String get postcardTranslating => '翻訳しています';

  @override
  String get postcardTranslationRecheck => 'もう一度確認する';

  @override
  String get postcardTranslationFailed => '翻訳できなかったため、原文を表示しています';

  @override
  String get postcardViewThread => '交わしたポストカードを見る';

  @override
  String get postcardViewThreadDescription => 'この相手と交わしたポストカードをすべて表示します。';

  @override
  String get postcardWriteErrorAlreadySent =>
      '先に送ったポストカードがすでに届いています。今書いた文章は送らずに残してあります。';

  @override
  String get postcardWriteErrorConflict => 'すでに送信済みか、処理中のリクエストです。';

  @override
  String get postcardWriteErrorContent => 'ポストカードの内容をご確認ください。';

  @override
  String get postcardWriteErrorForbidden => 'このマッチにはポストカードを送れません。';

  @override
  String get postcardWriteErrorGeneric => 'ポストカードの送信中にエラーが発生しました。もう一度お試しください。';

  @override
  String get postcardWriteErrorLength => 'ポストカードは1文字以上200文字以内で書いてください。';

  @override
  String get postcardWriteErrorMatchNotFound => 'マッチ情報が見つかりません。';

  @override
  String get postcardWriteSend => 'このポストカードを送る';

  @override
  String get postcardWriteSendShort => '送る';

  @override
  String postcardWriteTranslationHint(String language) {
    return '相手には$languageに翻訳して届きます。';
  }

  @override
  String get postcardWriteViewSent => '送ったものを見る';

  @override
  String get profileAccountDelete => '退会';

  @override
  String get profileAccountDeleteCaption =>
      'すべての写真・マッチ・ポストカードが完全に削除され、元に戻せません。';

  @override
  String get profileAccountDeleteConfirmMessage =>
      'すべての写真・マッチ・ポストカードが完全に削除され、元に戻すことはできません。';

  @override
  String get profileAccountDeleteConfirmTitle => '本当に退会しますか？';

  @override
  String get profileAccountDeleteFailed => '退会できませんでした。もう一度お試しください。';

  @override
  String get profileAccountDeleting => '退会の手続き中...';

  @override
  String get profileAccountLoggingOut => 'ログアウト中...';

  @override
  String get profileAccountLoginInfoLoadFailedRetry =>
      'ログイン情報を読み込めませんでした。もう一度試す';

  @override
  String get profileAccountLoginInfoSection => 'ログイン情報';

  @override
  String get profileAccountLogout => 'ログアウト';

  @override
  String get profileAccountLogoutConfirmMessage => 'もう一度使うにはログインが必要です。';

  @override
  String get profileAccountLogoutConfirmTitle => 'ログアウトしますか？';

  @override
  String get profileAccountLogoutFailed => 'ログアウトできませんでした。もう一度お試しください。';

  @override
  String get profileAccountManageSection => 'アカウント管理';

  @override
  String get profileAccountTitle => 'アカウント';

  @override
  String get profileAppInfoContact => 'お問い合わせ';

  @override
  String get profileAppInfoContactSubject => '[DALMお問い合わせ]';

  @override
  String get profileAppInfoPrivacyPolicyOpenFailed => 'プライバシーポリシーを開けませんでした。';

  @override
  String get profileAppInfoTerms => '利用規約';

  @override
  String get profileAppInfoTermsOpenFailed => '利用規約を開けませんでした。';

  @override
  String get profileAppInfoTitle => 'アプリ情報';

  @override
  String profileAppInfoVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get profileAppInfoVersionFailed => 'バージョンを確認できませんでした。';

  @override
  String get profileAppInfoVersionLabel => 'アプリのバージョン';

  @override
  String get profileAppInfoVersionLoading => 'バージョンを確認中...';

  @override
  String profileCalendarDay(String month, int day) {
    return '$month月$day日';
  }

  @override
  String profileCalendarDayRecorded(String month, int day) {
    return '$month月$day日、記録あり';
  }

  @override
  String profileCalendarRecordedDays(String month, int days) {
    return '$month月は$days日記録しました';
  }

  @override
  String get profileCalendarReload => 'カレンダーを読み込み直す';

  @override
  String get profileCalendarTitle => '記録カレンダー';

  @override
  String get profileErrorInvalidLoginProviderResponse =>
      'ログイン方法の応答の形式が正しくありません。';

  @override
  String get profileErrorInvalidProfileResponse => 'プロフィールの応答の形式が正しくありません。';

  @override
  String get profileErrorInvalidStats => 'プロフィールの統計の形式が正しくありません。';

  @override
  String get profileErrorLoginProviderLoadFailed => 'ログイン方法を読み込めませんでした。';

  @override
  String get profileErrorProfileLoadFailed => 'プロフィールを読み込めませんでした。';

  @override
  String get profileIdentityFallbackName => 'わたし';

  @override
  String get profileIdentityLoadFailed => 'プロフィールを読み込めませんでした。';

  @override
  String profileIdentityRecordingSince(int year, String month) {
    return '$year年$month月から記録中';
  }

  @override
  String get profileLanguageServerNote => '一部の文言は韓国語で表示されることがあります。';

  @override
  String get profileLanguageSystem => '端末の設定に合わせる';

  @override
  String get profileLanguageSystemValue => '端末の設定';

  @override
  String get profileLanguageTitle => '言語';

  @override
  String profileLifetimeCount(int count) {
    return '全部で$countの場面を記録しました。';
  }

  @override
  String get profileLifetimeLoading => '記録を読み込んでいます。';

  @override
  String get profileLifetimeTitle => 'これまでの記録';

  @override
  String get profileLifetimeViewMoments => '瞬間を見る';

  @override
  String get profileLoginAppleAccount => 'Appleアカウント';

  @override
  String get profileLoginConnected => '連携済み';

  @override
  String get profileLoginEmailPrivate => 'メールは公開されません。';

  @override
  String get profileLoginKakaoAccount => 'カカオアカウント';

  @override
  String get profileMonthCardEmptyHeadline => '残した場面はありません。';

  @override
  String get profileMonthCardPendingDetail => '今月の写真が3枚集まると見られます。';

  @override
  String get profileMonthCardPendingHeadline => '記録がたまると、\nまなざしを読み解きます。';

  @override
  String profileMonthCardPhotoCount(int count) {
    return '写真$count枚';
  }

  @override
  String get profileMonthCardTooFewHeadline => '記録が少なく、\nまなざしを読み取れませんでした。';

  @override
  String profileMonthCardTopDetail(int count, String label, int share) {
    return '写真$count枚 · $label $share%';
  }

  @override
  String profileMonthCardTopHeadline(String label) {
    return '「$label」の場面を\nいちばん多く写しました。';
  }

  @override
  String profileMonthName(String month) {
    return '$month月';
  }

  @override
  String get profileNotificationBlockedAllow => '通知を許可する';

  @override
  String get profileNotificationBlockedMessage =>
      'スマートフォンでDALMの通知が許可されていないため、下でオンにしている通知も届きません。';

  @override
  String get profileNotificationBlockedOpenSettings => '設定を開く';

  @override
  String get profileNotificationLoadFailedRetry => '通知設定を読み込めませんでした。もう一度試す';

  @override
  String get profileNotificationMatchDescription => '新しいマッチが見つかったらお知らせします。';

  @override
  String get profileNotificationMatchTitle => '平行する瞬間の発見';

  @override
  String get profileNotificationPostcardDescription => '匿名のポストカードが届いたらお知らせします。';

  @override
  String get profileNotificationPostcardTitle => '新しいポストカード';

  @override
  String get profileNotificationSaveFailed => '通知設定を保存できませんでした。もう一度お試しください。';

  @override
  String get profileNotificationSearchExpiredDescription =>
      'マッチの結果と記録の保管についてお知らせします。';

  @override
  String get profileNotificationSearchExpiredTitle => '7日間の探索の終了';

  @override
  String get profileNotificationTimeQuietLabel => '通知を控える時間';

  @override
  String get profileNotificationTimeQuietValue => '午後11:00–午前8:00';

  @override
  String get profileNotificationTimeRecordLabel => '記録のお知らせ時間';

  @override
  String get profileNotificationTimeRecordValue => '午後9:00';

  @override
  String get profileNotificationTitle => '通知設定';

  @override
  String get profileNotificationValidationDescription =>
      '写真の確認が終わったら、結果をお知らせします。';

  @override
  String get profileNotificationValidationTitle => '写真の分析結果';

  @override
  String profilePhotoCount(int count) {
    return '$count枚';
  }

  @override
  String profilePhotoCountCompact(int count) {
    return '$count枚';
  }

  @override
  String get profilePrivacyDataUseDescription =>
      '個人を特定できないように処理した一部のデータが、サービスの改善に使われることがあります。';

  @override
  String get profilePrivacyDataUseHelper => '詳しくはプライバシーポリシーでご確認いただけます。';

  @override
  String get profilePrivacyDataUseTitle => 'サービス改善のためのデータ利用';

  @override
  String get profilePrivacyExifDescription =>
      '日付・端末・位置情報を含むEXIFを、共有する前に取り除きます。';

  @override
  String get profilePrivacyExifHelper => '相手には写真と匿名の番号だけが表示されます。';

  @override
  String get profilePrivacyExifTitle => '撮影情報の自動削除';

  @override
  String get profilePrivacyMenuBlockedUsers => 'ブロックした匿名ユーザー';

  @override
  String get profilePrivacyMenuBlockedUsersCaption => 'ブロックリストを確認して、解除できます。';

  @override
  String get profilePrivacyMenuHiddenPostcards => '非表示のポストカード';

  @override
  String get profilePrivacyMenuHiddenPostcardsCaption => '再表示したり、完全に削除したりできます。';

  @override
  String get profilePrivacyMenuReports => '通報履歴';

  @override
  String get profilePrivacyMenuReportsCaption => '対応状況と結果を確認できます。';

  @override
  String get profilePrivacyTitle => 'プライバシーと安全';

  @override
  String profileSceneAnalyzedCount(int count) {
    return '分析した写真 $count枚';
  }

  @override
  String get profileSceneCategoryMood => '雰囲気';

  @override
  String get profileSceneCategoryObject => 'もの';

  @override
  String get profileSceneCategoryScene => '場面';

  @override
  String profileSceneCellSemantics(String label, int count) {
    return '$label $count枚';
  }

  @override
  String get profileSceneEmpty => '分析された写真の特徴はまだありません。';

  @override
  String get profileSceneFootnote => 'マッチに使われた写真の特徴を、月ごとにまとめた結果です。';

  @override
  String profileSceneLead(String label) {
    return 'いちばん多く写した特徴は $label';
  }

  @override
  String profileSceneLeadSemantics(String label, int count, int percent) {
    return 'いちばん多く写した特徴は$label、$count枚、分析した写真の$percent%';
  }

  @override
  String profileSceneLeadWithCategory(String label, String category) {
    return 'いちばん多く写した特徴は $label · $category';
  }

  @override
  String profileSceneShare(int percent) {
    return '分析した写真の$percent%';
  }

  @override
  String get profileSceneTitle => 'いちばん多く写した場面';

  @override
  String get profileStatsFoundMoments => '発見した瞬間';

  @override
  String get profileStatsReceivedPostcards => 'ポストカード';

  @override
  String get profileStatsRecordedScenes => '記録した場面';

  @override
  String get profileTabTitle => 'マイページ';

  @override
  String get profileTimeEmpty => '記録なし';

  @override
  String profileTimeMostly(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': '朝',
      'afternoon': '午後',
      'evening': '夕方',
      'night': '夜',
      'other': '',
    });
    return '主に$_temp0に記録しました';
  }

  @override
  String profileTimePeakSemantics(int hour, int count) {
    return 'いちばん多く記録した時間 $hour時、$count枚';
  }

  @override
  String profileTimePeakSentence(int from, int to, int count) {
    return '$from時から$to時のあいだに$count枚を記録しました。';
  }

  @override
  String profileTimePeriodLabel(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'morning': '朝',
      'afternoon': '午後',
      'evening': '夕方',
      'night': '夜',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String profileTimePeriodRange(String from, String to) {
    return '$from–$to時';
  }

  @override
  String get profileTimeTitle => 'よく過ごした時間帯';

  @override
  String get profileVisionHeadlineAnalyzing => '今月の記録を\nまだ読み解いています。';

  @override
  String profileVisionHeadlinePastMonth(String month, int count) {
    return '$month月の$countの瞬間に、\nあなただけのまなざしが映っています。';
  }

  @override
  String profileVisionHeadlineThisMonth(int count) {
    return '今月の$countの瞬間に、\nあなただけのまなざしが映っています。';
  }

  @override
  String profileVisionHeadlineTooFewPast(String month) {
    return '$month月は記録が少なく、\nまなざしを読み取れませんでした。';
  }

  @override
  String profileVisionHeroMeta(int year, String month, int count) {
    return '$year年$month月 · 写真$count枚';
  }

  @override
  String get profileVisionLoadFailedRetry => '月ごとのまなざしのまとめを読み込めませんでした。もう一度試す';

  @override
  String profileVisionStatsFoundValue(int count) {
    return '$count';
  }

  @override
  String get profileVisionStatsRecordedDaysLabel => '記録した日';

  @override
  String profileVisionStatsRecordedDaysValue(int count) {
    return '$count日';
  }

  @override
  String get profileVisionStatsStreakLabel => '最長連続記録';

  @override
  String profileVisionStatsStreakValue(int count) {
    return '$count日';
  }

  @override
  String profileVisionTitleMonth(String month) {
    return '$month月のまなざし';
  }

  @override
  String get profileVisionTitlePast => '過ぎた月のまなざし';

  @override
  String get profileVisionTitleThisMonth => '今月のまなざし';

  @override
  String profileWeekdayMostOn(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '0': '日',
      '1': '月',
      '2': '火',
      '3': '水',
      '4': '木',
      '5': '金',
      '6': '土',
      'other': '',
    });
    return '$_temp0曜日がいちばん多い';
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
    return '曜日ごとの記録：日曜 $sun枚、月曜 $mon枚、火曜 $tue枚、水曜 $wed枚、木曜 $thu枚、金曜 $fri枚、土曜 $sat枚';
  }

  @override
  String profileWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '0': '日',
      '1': '月',
      '2': '火',
      '3': '水',
      '4': '木',
      '5': '金',
      '6': '土',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get profileWeekdayTitle => 'よく記録した曜日';

  @override
  String get safetyAnonymousUser => '匿名ユーザー';

  @override
  String get safetyBlockDialogConfirm => 'ブロックする';

  @override
  String get safetyBlockDialogMessage =>
      'ブロックすると、お互いの写真が再びマッチすることはなく、やりとりしたポストカードはあなたの画面で非表示になります。';

  @override
  String get safetyBlockDialogNoteUnblock =>
      '「わたし › プライバシーと安全 › ブロックした匿名ユーザー」から解除できます。';

  @override
  String get safetyBlockDialogNoteUnknown => 'ブロックしたことは相手に伝わりません。';

  @override
  String get safetyBlockDialogTitle => '相手をブロックしますか？';

  @override
  String get safetyBlockErrorAlreadyBlocked => 'すでにブロックしているユーザーです。';

  @override
  String get safetyBlockErrorCheckUser => 'ブロックするユーザーの情報をご確認ください。';

  @override
  String get safetyBlockErrorGeneric => 'ユーザーをブロックできませんでした。';

  @override
  String get safetyBlockErrorNotAllowed => 'このユーザーはブロックできません。';

  @override
  String get safetyBlockErrorNotFound => 'ブロックするユーザーが見つかりません。';

  @override
  String safetyBlockedUserBlockedAt(String date) {
    return '$dateにブロック';
  }

  @override
  String get safetyBlockedUserUnblock => '解除';

  @override
  String get safetyBlockedUsersDescription =>
      'ブロックしたユーザーとは写真がマッチせず、ポストカードのやりとりもできません。';

  @override
  String get safetyBlockedUsersEmpty => 'ブロックしたユーザーはいません。';

  @override
  String get safetyBlockedUsersErrorForbidden => 'この操作を行う権限がありません。';

  @override
  String get safetyBlockedUsersErrorGeneric => 'ブロックしたユーザーの情報を処理中にエラーが発生しました。';

  @override
  String get safetyBlockedUsersErrorNotFound => 'このユーザーが見つかりません。';

  @override
  String get safetyBlockedUsersInfoDescription =>
      'これからはまたマッチすることがありますが、以前の写真とポストカードは自動では元に戻りません。';

  @override
  String get safetyBlockedUsersInfoHelper => 'ブロックを解除したことは相手に知らされません。';

  @override
  String get safetyBlockedUsersInfoTitle => 'ブロックを解除するとどうなりますか？';

  @override
  String get safetyBlockedUsersTitle => 'ブロックした匿名ユーザー';

  @override
  String safetyDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get safetyHiddenErrorGeneric => '非表示の項目を処理できませんでした。もう一度お試しください。';

  @override
  String get safetyHiddenErrorMomentPagesRepeated =>
      '非表示の瞬間の一覧で、同じページが繰り返されています。';

  @override
  String get safetyHiddenErrorPostcardPagesRepeated =>
      '非表示のポストカードの一覧で、同じページが繰り返されています。';

  @override
  String get safetyHiddenItemsInfoDescription =>
      '相手の写真とお互いの結果が、発見の一覧にまた表示されます。';

  @override
  String get safetyHiddenItemsInfoHelper => '相手には何も通知されません。';

  @override
  String get safetyHiddenItemsInfoTitle => '再表示するとどうなりますか？';

  @override
  String get safetyHiddenItemsTitle => '非表示の項目';

  @override
  String get safetyHiddenMomentUntitled => 'タイトルのない瞬間';

  @override
  String get safetyHiddenMomentsDescription =>
      '非表示にした瞬間はほかの一覧に表示されず、いつでも元に戻せます。';

  @override
  String get safetyHiddenMomentsEmpty => '非表示の瞬間はありません。';

  @override
  String get safetyHiddenPostcardDeleteNotice =>
      '完全に削除するには、ポストカードを再表示してから削除メニューをご利用ください。';

  @override
  String get safetyHiddenPostcardPhotoLabel => '非表示にしたポストカードの写真';

  @override
  String get safetyHiddenPostcardsDescription =>
      '非表示にしたポストカードは「ポストカード」タブに表示されませんが、削除はされません。';

  @override
  String get safetyHiddenPostcardsEmpty => '非表示のポストカードはありません。';

  @override
  String get safetyHiddenRestore => '再表示';

  @override
  String safetyHiddenTabMoments(int count) {
    return '瞬間 $count';
  }

  @override
  String safetyHiddenTabPostcards(int count) {
    return 'ポストカード $count';
  }

  @override
  String get safetyInquiryCopyEmail => 'メールアドレスをコピー';

  @override
  String get safetyInquiryDescription => '通報の対応についてご不明な点があれば、お問い合わせください。';

  @override
  String get safetyInquiryEmailAppUnavailable =>
      'メールアプリを開けなかったため、お問い合わせ先をコピーしました。';

  @override
  String safetyInquiryEmailBody(String number) {
    return '通報番号：$number\n\nお問い合わせ内容をご記入ください。';
  }

  @override
  String get safetyInquiryEmailCopied => 'お問い合わせ用のメールアドレスをコピーしました。';

  @override
  String get safetyInquiryEmailLabel => '連絡先';

  @override
  String get safetyInquiryEmailSubject => '[DALMお問い合わせ] 通報履歴について';

  @override
  String get safetyInquiryOpenEmailApp => 'メールアプリを開く';

  @override
  String get safetyInquiryReportNumberLabel => '通報番号';

  @override
  String get safetyReportCompleteBlockToo => 'このユーザーもブロックする';

  @override
  String get safetyReportCompleteDescription => '写真はすぐに非表示にします。運営チームが内容を確認します。';

  @override
  String get safetyReportCompleteHeadline => '通報を受け付けました。';

  @override
  String get safetyReportCompleteTitle => '通報完了';

  @override
  String get safetyReportDescriptionHint => '補足説明を入力できます。（任意）';

  @override
  String get safetyReportDetailFooterBlocked => '通報とあわせて相手をブロックしました。';

  @override
  String get safetyReportDetailFooterChecking => '受け付けた通報の対象を確認しています。';

  @override
  String get safetyReportDetailFooterHidden => '通報後、あなたの一覧では非表示になりました。';

  @override
  String get safetyReportDetailNoViolationDescription =>
      '運営ポリシーへの違反は確認できませんでした。';

  @override
  String get safetyReportDetailNoViolationTitle => '通報の確認が完了しました。';

  @override
  String get safetyReportDetailProcessSection => '対応の流れ';

  @override
  String get safetyReportDetailResolvedDescription => '運営ポリシーに違反していることを確認しました。';

  @override
  String get safetyReportDetailResolvedTitlePhoto => '通報した写真への対応が完了しました。';

  @override
  String get safetyReportDetailResolvedTitlePostcard =>
      '通報したポストカードへの対応が完了しました。';

  @override
  String get safetyReportDetailResolvedTitleUnknown => '通報の対象への対応が完了しました。';

  @override
  String get safetyReportDetailResolvedTitleUser => '通報したユーザーへの対応が完了しました。';

  @override
  String get safetyReportDetailReviewingDescription => '運営チームが通報の内容を確認しています。';

  @override
  String get safetyReportDetailReviewingTitle => '通報の内容を確認しています。';

  @override
  String get safetyReportDetailStepCurrent => '現在の状況';

  @override
  String get safetyReportDetailStepReceivedDescription => '通報の内容を受け付けました。';

  @override
  String get safetyReportDetailStepReceivedTitle => '通報の受付';

  @override
  String get safetyReportDetailStepResolvedDescription => '通報の対象に必要な対応を完了しました。';

  @override
  String get safetyReportDetailTargetSection => '通報の対象';

  @override
  String get safetyReportDetailTitle => '通報の詳細';

  @override
  String safetyReportDisplayId(String segment) {
    return '通報 $segment';
  }

  @override
  String get safetyReportErrorCheckContent => '通報の内容をご確認ください。';

  @override
  String get safetyReportErrorDetailTooLong => '補足説明は1,000文字以内で入力してください。';

  @override
  String get safetyReportErrorDuplicate => 'すでに受け付けた通報です。';

  @override
  String get safetyReportErrorGeneric => '通報の受付中にエラーが発生しました。もう一度お試しください。';

  @override
  String get safetyReportErrorNotAllowed => 'この対象は通報できません。';

  @override
  String get safetyReportErrorNotFound => '通報の対象が見つかりません。';

  @override
  String get safetyReportFalseWarning => '虚偽の通報が繰り返されると、サービスのご利用が制限されることがあります。';

  @override
  String get safetyReportHelpContact => 'お問い合わせ';

  @override
  String get safetyReportHelpTitle => 'ほかにお困りのことはありますか？';

  @override
  String get safetyReportHiddenUntilReviewed => '通報すると、確認が終わるまで非表示になります。';

  @override
  String safetyReportHistoryCardSemantic(String reason, String status) {
    return '$reason、$status';
  }

  @override
  String get safetyReportHistoryDescription =>
      '写真とポストカードは通報するとすぐに非表示になり、対応の結果は通知でお知らせします。';

  @override
  String get safetyReportHistoryEmpty => '通報した履歴はありません。';

  @override
  String get safetyReportHistoryErrorCheckInfo => '通報の情報をご確認ください。';

  @override
  String get safetyReportHistoryErrorForbidden => '通報履歴を確認する権限がありません。';

  @override
  String get safetyReportHistoryErrorGeneric => '通報履歴の処理中にエラーが発生しました。';

  @override
  String get safetyReportHistoryErrorNotFound => '通報履歴が見つかりません。';

  @override
  String get safetyReportHistoryHiddenLabel => '非表示';

  @override
  String safetyReportHistoryMeta(String id, String date) {
    return '$id · $date受付';
  }

  @override
  String get safetyReportHistoryTitle => '通報履歴';

  @override
  String safetyReportPhotoOwner(String name) {
    return '$nameの写真';
  }

  @override
  String get safetyReportPhotoSemantic => '通報対象の写真';

  @override
  String get safetyReportProcessingTimeDefault => '最大24時間';

  @override
  String get safetyReportQuestion => 'どのような問題がありましたか？';

  @override
  String get safetyReportQuestionHint => 'もっとも近い理由をひとつ選んでください。';

  @override
  String get safetyReportReasonAdvertisement => '広告や外部連絡先への誘導';

  @override
  String get safetyReportReasonHateOrDiscrimination => '憎悪または差別的な内容';

  @override
  String get safetyReportReasonImpersonation => '他人の写真の無断使用';

  @override
  String get safetyReportReasonInappropriatePhoto => '不快・不適切な写真';

  @override
  String get safetyReportReasonOffensivePostcard => '不適切なポストカード';

  @override
  String get safetyReportReasonOther => 'その他';

  @override
  String get safetyReportReasonPersonalInformation => '個人情報の公開';

  @override
  String get safetyReportReasonSexualOrViolent => '性的または暴力的な内容';

  @override
  String get safetyReportReasonUnknown => '通報の理由を確認中';

  @override
  String get safetyReportReporterPrivate => '通報した人の情報は相手に公開されません。';

  @override
  String get safetyReportResultEstimateLabel => '対応の目安';

  @override
  String get safetyReportResultNotice => '確認の結果は通知でお知らせします。';

  @override
  String get safetyReportResultNumberLabel => '受付番号';

  @override
  String get safetyReportStatusNoViolation => '違反なし';

  @override
  String get safetyReportStatusResolved => '対応完了';

  @override
  String get safetyReportStatusReviewing => '確認中';

  @override
  String get safetyReportSubmit => '通報する';

  @override
  String get safetyReportTargetPhoto => '通報した写真';

  @override
  String get safetyReportTargetPostcard => '通報したポストカード';

  @override
  String get safetyReportTargetUnknown => '通報の対象';

  @override
  String get safetyReportTargetUser => '通報したユーザー';

  @override
  String get safetyReportTitlePhoto => '写真を通報';

  @override
  String get safetyReportTitlePostcard => 'ポストカードを通報';

  @override
  String get safetyReportTitleUser => 'ユーザーを通報';
}
