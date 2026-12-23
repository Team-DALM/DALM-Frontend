import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/home/presentation/view_models/home_view_model.dart';
import '../features/match/presentation/view_models/match_detail_view_model.dart';
import '../features/moment/data/providers/moment_data_providers.dart';
import '../features/moment/presentation/view_models/moment_list_view_model.dart';
import '../features/notification/presentation/providers/fcm_registration_providers.dart';
import '../features/notification/presentation/view_models/notification_list_view_model.dart';
import '../features/postcard/presentation/postcard_providers.dart';
import '../features/profile/presentation/view_models/profile_view_model.dart';

/// 화면 언어가 바뀐 것을 알아채 [onChanged]를 부른다.
///
/// 나 탭에서 언어를 바꿨을 때와, 기기 설정을 따르는 중에 기기 언어가
/// 바뀌었을 때 모두 해당한다. 처음 그릴 때나 같은 언어로 다시 그릴 때는
/// 부르지 않는다.
class LanguageChangeSync extends ConsumerStatefulWidget {
  const LanguageChangeSync({
    super.key,
    required this.child,
    this.onChanged = refreshForLanguageChange,
  });

  final Widget child;
  final void Function(WidgetRef ref) onChanged;

  @override
  ConsumerState<LanguageChangeSync> createState() => _LanguageChangeSyncState();
}

class _LanguageChangeSyncState extends ConsumerState<LanguageChangeSync> {
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    final previous = _languageCode;
    _languageCode = code;
    if (previous == null || previous == code) return;
    // 화면 밖 문구와 요청 헤더([DalmL10n.current])가 새 언어로 바뀐 뒤에 부른다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onChanged(ref);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// 서버 문구가 든 데이터를 새 언어로 다시 불러오고, 푸시 언어를 갱신한다.
///
/// 서버는 요청 언어(`Accept-Language`)로 알림 문구, 거절 사유, 이달 요약,
/// 시선 태그 이름, 사진 제목, 매칭 설명, 받은 엽서 번역을 준다. 이미 받아 둔 한국어 목록이
/// 남지 않게, 화면 밖에서도 살아 있는 데이터를 버린다. 매칭 상세는 순간 탭 카드와
/// 엽서 카드가 계속 듣고 있어 남아 있으므로 함께 버린다. 상세 화면처럼 떠날 때
/// 버려지는 데이터는 다시 들어갈 때 새 언어로 받는다.
/// 푸시는 요청 헤더가 없어서 서버가 토큰마다 저장한 언어로 보내므로,
/// 같은 토큰을 새 언어로 다시 등록한다(로그인 전이면 하지 않는다).
void refreshForLanguageChange(WidgetRef ref) {
  ref
    ..invalidate(homeViewModelProvider)
    ..invalidate(currentMonthMomentsProvider)
    ..invalidate(currentMonthMomentSummaryProvider)
    ..invalidate(monthMomentsProvider)
    ..invalidate(monthMomentSummaryProvider)
    ..invalidate(momentListViewModelProvider)
    ..invalidate(notificationListViewModelProvider)
    ..invalidate(profileViewModelProvider)
    // 매칭 설명은 요청 언어로 온다.
    ..invalidate(matchDetailViewModelProvider)
    // 받은 엽서 번역은 요청 언어로 오므로 새 언어로 다시 받는다.
    ..invalidate(postcardArchiveProvider)
    ..invalidate(postcardConversationProvider)
    ..invalidate(postcardTargetProvider)
    // 엽서함 목록의 사진 제목. 최신 엽서가 그대로면 스스로 다시 받지 않는다.
    ..invalidate(postcardMatchedMomentsProvider);
  if (ref.exists(fcmRegistrationControllerProvider)) {
    try {
      unawaited(
        ref.read(fcmRegistrationControllerProvider).onLanguageChanged(),
      );
    } on Object {
      // Firebase를 시작하지 못했으면 다시 등록할 토큰도 없다.
    }
  }
}
