import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/fcm_registration_providers.dart';

/// 화면 언어가 바뀌면 푸시 토큰을 새 언어로 다시 등록한다.
///
/// 푸시는 요청 헤더가 없어서 서버가 토큰마다 저장한 언어로 보낸다.
/// 나 탭에서 언어를 바꿨을 때와, 기기 설정을 따르는 중에 기기 언어가
/// 바뀌었을 때 모두 여기서 알아챈다. 푸시 등록을 시작하지 않았으면
/// (로그인 전, 알림 권한 없음) 아무것도 하지 않는다.
class PushLanguageSync extends ConsumerStatefulWidget {
  const PushLanguageSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushLanguageSync> createState() => _PushLanguageSyncState();
}

class _PushLanguageSyncState extends ConsumerState<PushLanguageSync> {
  String? _languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = Localizations.localeOf(context).languageCode;
    final previous = _languageCode;
    _languageCode = code;
    if (previous == null || previous == code) return;
    // 화면 밖 문구([DalmL10n.current])가 새 언어로 바뀐 뒤에 등록한다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !ref.exists(fcmRegistrationControllerProvider)) return;
      ref.read(fcmRegistrationControllerProvider).onLanguageChanged();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
