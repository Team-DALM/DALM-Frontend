import 'package:dalm/core/network/auth/session_end.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 서버가 로그인을 끝내 로그인 화면에 왔으면 그 이유를 한 번 알려 준다.
class SessionEndNotice extends ConsumerStatefulWidget {
  const SessionEndNotice({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SessionEndNotice> createState() => _SessionEndNoticeState();
}

class _SessionEndNoticeState extends ConsumerState<SessionEndNotice> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showReason());
  }

  void _showReason() {
    if (!mounted) return;
    final reason = ref.read(sessionEndProvider.notifier).take();
    if (reason == null) return;

    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      // 앞 화면에서 남은 실패 안내 뒤로 밀리지 않게 한다.
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: DalmWordText(switch (reason) {
            SessionEndReason.expired => l10n.authSessionExpired,
            SessionEndReason.restricted => l10n.authLoginAccountRestricted,
          }),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
