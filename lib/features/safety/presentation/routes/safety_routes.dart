import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/match/presentation/routes/match_management.dart';
import 'package:dalm/features/match/presentation/view_models/match_detail_view_model.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/view_models/block_user_view_model.dart';
import 'package:dalm/features/safety/presentation/view_models/blocked_users_view_model.dart';
import 'package:dalm/features/safety/presentation/view_models/hidden_items_view_model.dart';
import 'package:dalm/features/safety/presentation/views/photo_report_screen.dart';
import 'package:dalm/features/safety/presentation/widgets/block_user_dialog.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:dalm/features/safety/presentation/views/blocked_users_screen.dart';
import 'package:dalm/features/safety/presentation/views/hidden_items_screen.dart';
import 'package:dalm/features/safety/presentation/views/report_detail_screen.dart';
import 'package:dalm/features/safety/presentation/views/report_history_screen.dart';
import 'package:go_router/go_router.dart';

abstract final class SafetyRouteLocations {
  static const _safety = '/safety';
  static const hiddenPostcards = '$_safety/hidden-postcards';
  static const blockedUsers = '$_safety/blocked-users';
  static const reports = '$_safety/reports';
  static const reportDetailPattern = '$reports/:reportId';

  static String reportDetail(String reportId) => '$reports/$reportId';
}

final safetyRootRoutes = <RouteBase>[
  GoRoute(
    path: SafetyRouteLocations.hiddenPostcards,
    builder: (context, state) {
      return const HiddenItemsScreen();
    },
  ),
  GoRoute(
    path: SafetyRouteLocations.blockedUsers,
    builder: (context, state) {
      return const BlockedUsersScreen();
    },
  ),
  GoRoute(
    path: SafetyRouteLocations.reports,
    builder: (_, _) => const ReportHistoryScreen(),
    routes: [
      GoRoute(
        path: ':reportId',
        builder: (_, state) =>
            ReportDetailScreen(reportId: state.pathParameters['reportId']!),
      ),
    ],
  ),
];

Future<void> openSafetyReport(
  BuildContext context,
  WidgetRef ref, {
  required ReportTargetType targetType,
  required String targetId,
  required String preview,
}) async {
  final report = await Navigator.of(context, rootNavigator: true).push<Report>(
    MaterialPageRoute(
      builder: (_) => PhotoReportScreen.forTarget(
        targetType: targetType,
        targetId: targetId,
        targetPreview: preview,
      ),
    ),
  );
  if (!context.mounted || report == null) return;

  if (targetType == ReportTargetType.user) {
    _refreshAfterBlock(ref.invalidate);
  } else {
    ref.invalidate(postcardArchiveProvider);
    ref.invalidate(postcardConversationProvider);
    ref.invalidate(hiddenItemsProvider);
    if (targetType == ReportTargetType.postcard) {
      ref.invalidate(postcardTargetProvider(targetId));
    }
  }

  await context.push<void>(SafetyRouteLocations.reportDetail(report.id));
}

/// 차단할지 묻고, 차단하면 [onBlocked]를 부른다. 없으면 순간들 탭으로 보낸다.
Future<void> openBlockUser(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
  VoidCallback? onBlocked,
}) {
  return BlockUserDialog.show(
    context,
    onBlock: () => _blockUser(
      context,
      ref,
      userId,
      onBlocked ?? () => context.go(AppRoutes.moments),
    ),
  );
}

Future<void> _blockUser(
  BuildContext context,
  WidgetRef ref,
  String userId,
  VoidCallback onBlocked,
) async {
  // 기다리는 동안 화면을 나가도 목록을 새로 받고 실패를 알리도록 미리 잡아 둔다.
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.safetyBlockErrorGeneric;
  final blocking = container.listen(blockUserViewModelProvider, (_, _) {});
  try {
    if (blocking.read().isBlocking) return;
    final succeeded = await container
        .read(blockUserViewModelProvider.notifier)
        .block(userId);

    if (succeeded) {
      _refreshAfterBlock(container.invalidate);
      if (context.mounted && isOnTop(context)) onBlocked();
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(blocking.read().errorMessage ?? failed)),
      );
  } finally {
    blocking.close();
  }
}

/// 차단하면 서버가 주고받은 엽서까지 숨기므로 엽서함도 다시 불러온다.
void _refreshAfterBlock(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(postcardArchiveProvider);
  invalidate(postcardConversationProvider);
  invalidate(blockedUsersProvider);
  invalidate(matchDetailViewModelProvider);
  refreshMatchedLists(invalidate);
}
