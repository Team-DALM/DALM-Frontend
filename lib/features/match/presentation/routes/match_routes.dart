import 'package:dalm/app/router/app_placeholder_page.dart';
import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/match/presentation/views/match_evaluation_screen.dart';
import 'package:dalm/features/postcard/presentation/views/postcard_write_screen.dart';
import 'package:dalm/features/safety/presentation/routes/photo_report_complete_route_args.dart';
import 'package:dalm/features/safety/presentation/view_models/report_history_view_model.dart';
import 'package:dalm/features/safety/presentation/views/photo_report_complete_screen.dart';
import 'package:dalm/features/safety/presentation/views/photo_report_screen.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../pages/match_detail_page.dart';
import '../pages/match_reveal_page.dart';

abstract final class MatchRouteLocations {
  static const _matches = '/matches';
  static const detailPattern = '$_matches/:matchId';

  static String detail(String matchId) =>
      '$_matches/${Uri.encodeComponent(matchId)}';

  static String reveal(String matchId) => Uri(
    path: AppRoutes.matching,
    queryParameters: {'matchId': matchId},
  ).toString();

  static String similarity(String matchId) => '${detail(matchId)}/similarity';

  static String postcardWrite(String matchId) {
    return '${detail(matchId)}/postcard/write';
  }

  static String evaluation(String matchId) => '${detail(matchId)}/evaluation';

  static String report(String matchId) => '${detail(matchId)}/report';

  static String reportComplete(String matchId) => '${report(matchId)}/complete';
}

Widget _buildDetail(BuildContext context, GoRouterState state) {
  final matchId = state.pathParameters['matchId']!;

  return MatchDetailPage(
    matchId: matchId,
    onPostcardWrite: () =>
        context.push(MatchRouteLocations.postcardWrite(matchId)),
    onRate: () => context.push(MatchRouteLocations.evaluation(matchId)),
    onReportPhoto: () => context.push(MatchRouteLocations.report(matchId)),
  );
}

final matchRootRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.matching,
    builder: (context, state) {
      final id = state.uri.queryParameters['matchId'];
      if (id == null || id.isEmpty) {
        return AppPlaceholderPage(title: context.l10n.matchNotFound);
      }
      return MatchRevealPage(
        matchId: id,
        onOpen: () => context.replace(MatchRouteLocations.detail(id)),
      );
    },
  ),
  GoRoute(
    path: MatchRouteLocations.detailPattern,
    builder: _buildDetail,
    routes: [
      GoRoute(path: 'similarity', builder: _buildDetail),
      GoRoute(
        path: 'postcard/write',
        builder: (context, state) {
          return PostcardWriteScreen(matchId: state.pathParameters['matchId']!);
        },
      ),
      GoRoute(
        path: 'evaluation',
        builder: (context, state) {
          final matchId = state.pathParameters['matchId']!;

          return MatchEvaluationScreen(
            matchId: matchId,
            onReport: () {
              context.push(MatchRouteLocations.report(matchId));
            },
          );
        },
      ),
      GoRoute(
        path: 'report',
        builder: (context, state) {
          final matchId = state.pathParameters['matchId']!;

          return PhotoReportScreen(
            matchId: matchId,
            onSubmit: (report, partnerUserId) {
              // 신고한 매칭은 바로 숨겨진다. 완료 화면에서 뒤로 가도 그 사진이
              // 다시 보이지 않게, 상세 위가 아니라 순간들 탭 위에 쌓는다.
              final router = GoRouter.of(context);
              router.go(AppRoutes.moments);
              router.push<void>(
                MatchRouteLocations.reportComplete(matchId),
                extra: PhotoReportCompleteRouteArgs(
                  reportId: report.id,
                  partnerUserId: partnerUserId,
                ),
              );
            },
          );
        },
        routes: [
          GoRoute(
            path: 'complete',
            builder: (context, state) {
              final args = state.extra is PhotoReportCompleteRouteArgs
                  ? state.extra! as PhotoReportCompleteRouteArgs
                  : null;

              return PhotoReportCompleteScreen(
                // 신고 내역에 보이는 번호와 같은 짧은 번호를 보여 준다.
                reportId: args == null
                    ? '-'
                    : ReportRecord.shortIdOf(args.reportId),
                partnerUserId: args?.partnerUserId,
              );
            },
          ),
        ],
      ),
    ],
  ),
];
