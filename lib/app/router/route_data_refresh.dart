import 'dart:async';

import 'package:dalm/core/widgets/authenticated_network_image_provider.dart';
import 'package:dalm/features/home/presentation/view_models/home_view_model.dart';
import 'package:dalm/features/match/presentation/view_models/match_detail_view_model.dart';
import 'package:dalm/features/moment/data/providers/moment_data_providers.dart';
import 'package:dalm/features/moment/domain/entities/moment_status.dart';
import 'package:dalm/features/moment/presentation/routes/moment_routes.dart';
import 'package:dalm/features/moment/presentation/view_models/moment_list_view_model.dart';
import 'package:dalm/features/notification/presentation/providers/unread_notification_count_provider.dart';
import 'package:dalm/features/notification/presentation/view_models/notification_list_view_model.dart';
import 'package:dalm/features/postcard/presentation/postcard_providers.dart';
import 'package:dalm/features/postcard/presentation/routes/postcard_routes.dart';
import 'package:dalm/features/profile/presentation/routes/profile_routes.dart';
import 'package:dalm/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderBase;
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

void refreshRouteData(Ref ref, GoRouterState route, {required bool resumed}) {
  AuthenticatedNetworkImageProvider.retryFailed();
  switch (route.fullPath) {
    case AppRoutes.home:
      // 여기서 버리면(invalidate) 새로 받지 못했을 때 보여 주던 내용까지 사라진다.
      if (ref.exists(homeViewModelProvider)) {
        unawaited(ref.read(homeViewModelProvider.notifier).refresh());
      }
      _refreshCached(ref, unreadNotificationCountProvider);
    case AppRoutes.moments:
    case MomentRouteLocations.browsePattern:
      for (final status in [
        MomentStatus.searching,
        MomentStatus.matched,
        MomentStatus.expired,
      ]) {
        final provider = momentListViewModelProvider(status);
        if (ref.exists(provider) && !ref.read(provider).isLoading) {
          unawaited(ref.read(provider.notifier).refresh());
        }
      }
    case AppRoutes.postcards:
      _refreshCached(ref, postcardArchiveProvider);
    case PostcardRouteLocations.threadPattern:
      final matchId = route.pathParameters['matchId'];
      if (matchId != null) {
        _refreshCached(ref, postcardConversationProvider(matchId));
        _refreshCached(ref, matchDetailViewModelProvider(matchId));
      }
    case PostcardRouteLocations.detailPattern:
      final postcardId = route.pathParameters['postcardId'];
      if (postcardId != null) {
        final provider = postcardTargetProvider(postcardId);
        final matchId = ref.exists(provider)
            ? ref.read(provider).value?.matchId
            : null;
        _refreshCached(ref, provider);
        if (matchId != null) {
          _refreshCached(ref, postcardConversationProvider(matchId));
          _refreshCached(ref, matchDetailViewModelProvider(matchId));
        } else if (resumed) {
          _refreshCached(ref, postcardArchiveProvider);
        }
      }
    case AppRoutes.profile:
      _refreshCached(ref, profileViewModelProvider);
      _refreshCached(ref, currentMonthMomentsProvider);
      _refreshCached(ref, currentMonthMomentSummaryProvider);
    case ProfileRouteLocations.insight:
      _refreshCached(ref, currentMonthMomentSummaryProvider);
    case AppRoutes.notifications:
      if (ref.exists(notificationListViewModelProvider)) {
        unawaited(
          ref.read(notificationListViewModelProvider.notifier).refresh(),
        );
      }
  }
}

void _refreshCached<T>(Ref ref, ProviderBase<AsyncValue<T>> provider) {
  if (!ref.exists(provider) || ref.read(provider).isLoading) return;
  ref.invalidate(provider);
}
