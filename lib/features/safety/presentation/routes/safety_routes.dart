import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/match/presentation/view_models/match_detail_view_model.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_tab_count_provider.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:dalm/features/safety/domain/entities/report.dart';
import 'package:dalm/features/safety/presentation/view_models/blocked_users_view_model.dart';
import 'package:dalm/features/safety/presentation/view_models/hidden_items_view_model.dart';
import 'package:dalm/features/safety/presentation/views/photo_report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  ref.invalidate(postcardArchiveProvider);
  ref.invalidate(postcardConversationProvider);
  if (targetType == ReportTargetType.user) {
    ref.invalidate(blockedUsersProvider);
    ref.invalidate(matchDetailViewModelProvider);
    ref.invalidate(homeViewModelProvider);
    ref.invalidate(momentListViewModelProvider(MomentStatus.matched));
    ref.invalidate(momentTabCountProvider(MomentStatus.matched));
  } else {
    ref.invalidate(hiddenItemsProvider);
    if (targetType == ReportTargetType.postcard) {
      ref.invalidate(postcardTargetProvider(targetId));
    }
  }

  await context.push<void>(SafetyRouteLocations.reportDetail(report.id));
}
