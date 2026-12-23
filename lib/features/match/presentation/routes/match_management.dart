import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/match/data/providers/match_data_providers.dart';
import 'package:dalm/features/match/domain/entities/match_detail.dart';
import 'package:dalm/features/match/presentation/widgets/match_management_bottom_sheet.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_tab_count_provider.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/routes/safety_routes.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:go_router/go_router.dart';

/// 더보기에서 매칭 관리 창을 연다. 매칭 상세와 평가 화면이 함께 쓴다.
///
/// [partner]를 모르면 상대가 필요한 신고·차단 줄은 빠지고,
/// 숨기기와 사진 신고는 그대로 남는다.
Future<void> openMatchManagement(
  BuildContext context,
  WidgetRef ref, {
  required String matchId,
  required MatchPartner? partner,
  required VoidCallback onReportPhoto,
  VoidCallback? onRate,
}) {
  return showMatchManagementBottomSheet(
    context,
    onRate: onRate,
    onHide: () => _hideMatch(context, ref, matchId),
    onReport: onReportPhoto,
    onReportUser: partner == null
        ? null
        : () => openSafetyReport(
            context,
            ref,
            targetType: ReportTargetType.user,
            targetId: partner.id,
            preview: partner.nickname,
          ),
    onBlock: partner == null
        ? null
        : () => openBlockUser(context, ref, userId: partner.id),
  );
}

/// 사용자가 아직 이 화면을 보고 있는지. 뒤로 나가는 움직임 중에는
/// [BuildContext.mounted]가 참이어도 false라서, 이미 떠난 사용자를 다른 화면으로
/// 옮기지 않게 해 준다. 이 화면 위에 더보기나 확인 창만 떠 있으면 true다.
bool isOnTop(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route == null || route.isCurrent) return true;
  if (!route.isActive) return false;

  Route<dynamic>? top;
  // 바로 true를 돌려줘 아무것도 닫지 않고 맨 위 화면만 알아낸다.
  Navigator.of(context).popUntil((candidate) {
    top = candidate;
    return true;
  });
  return top is PopupRoute &&
      GoRouterState.of(context).pageKey == GoRouter.of(context).state.pageKey;
}

/// 매칭이 내 목록에서 빠졌을 때 그 매칭을 보여 주던 화면을 다시 불러온다.
void refreshMatchedLists(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(homeViewModelProvider);
  invalidate(momentListViewModelProvider(MomentStatus.matched));
  invalidate(momentTabCountProvider(MomentStatus.matched));
}

// 같은 매칭을 두 번 숨겨도 결과가 같아서 중복 요청을 따로 막지 않는다.
Future<void> _hideMatch(
  BuildContext context,
  WidgetRef ref,
  String matchId,
) async {
  // 기다리는 동안 화면을 나가도 목록을 새로 받고 실패를 알리도록 미리 잡아 둔다.
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.matchEvaluationHideFailed;
  try {
    await ref.read(updateMatchVisibilityProvider)(matchId, true);
    refreshMatchedLists(container.invalidate);
    if (context.mounted && isOnTop(context)) context.go(AppRoutes.moments);
  } on Object catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(error is NetworkException ? error.message : failed),
        ),
      );
  }
}
