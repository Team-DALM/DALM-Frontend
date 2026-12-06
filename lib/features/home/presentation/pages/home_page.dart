import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../match/presentation/routes/match_routes.dart';
import '../../../moment/presentation/routes/moment_routes.dart';

import '../view_models/home_view_model.dart';
import '../widgets/home_content.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  Uint8List? _selectedPhoto;

  Future<void> _selectPhoto() async {
    final photo = await context.push<Uint8List>(
      AppRoutes.photoUpload,
      extra: _selectedPhoto,
    );
    if (mounted && photo != null) setState(() => _selectedPhoto = photo);
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeViewModelProvider);

    return SafeArea(
      bottom: false,
      child: homeState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _HomeErrorView(
          message: error.toString(),
          onRetry: () {
            ref.read(homeViewModelProvider.notifier).refresh();
          },
        ),
        data: (home) => HomeContent(
          home: home,
          onRefresh: () {
            return ref.read(homeViewModelProvider.notifier).refresh();
          },
          selectedPhoto: home.canRegister ? _selectedPhoto : null,
          onPhotoUpload: _selectPhoto,
          onMatchTap: (matchId) {
            context.push(MatchRouteLocations.reveal(matchId));
          },
          onSearchingMomentTap: (photoId) {
            context.push(MomentRouteLocations.detail(photoId));
          },
        ),
      ),
    );
  }
}

class _HomeErrorView extends StatelessWidget {
  const _HomeErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('홈 데이터를 불러오지 못했어요.', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              message,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }
}
