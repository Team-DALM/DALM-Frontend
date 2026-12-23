import 'dart:async';

import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/core/error/network_exception.dart';
import 'package:dalm/features/match/presentation/pages/match_detail_page.dart';
import 'package:dalm/features/match/presentation/routes/match_routes.dart';
import 'package:dalm/features/photo/domain/entities/photo_analysis_progress.dart';
import 'package:dalm/features/photo/presentation/states/photo_upload_task_state.dart';
import 'package:dalm/features/photo/presentation/view_models/photo_upload_task_view_model.dart';
import 'package:dalm/features/photo/presentation/views/photo_analysis_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/app_rig.dart';

/// 화면은 뒤로 나가는 움직임이 끝날 때까지 약 0.5초 더 살아 있다. 그사이 온
/// 응답이 사용자가 이미 돌아간 화면을 바꾸면 안 된다.
void main() {
  final phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  const searching = PhotoAnalysisProgress(
    status: PhotoAnalysisStatus.searching,
    progress: 1,
    activeStep: 3,
  );

  Future<AppRig> openUploading(WidgetTester tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(
      rig.container.read(photoUploadTaskProvider.notifier).start('/none.jpg'),
    );
    rig.router.go(AppRoutes.photoUploading);
    await settle(tester);
    return rig;
  }

  testWidgets('아이폰에서 왼쪽 가장자리를 밀면 뒤로 간다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);
    expect(find.byType(MatchDetailPage), findsOneWidget);

    await tester.dragFrom(const Offset(5, 400), const Offset(320, 0));
    await settle(tester);

    expect(rig.stack, ['shell(/home)']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('홈에서 기다리기로 나가는 중에 분석 결과가 와도 홈에 남는다', (tester) async {
    final rig = await openUploading(tester);
    rig.upload.complete();
    await settle(tester);
    rig.progress.add(searching);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const Key('photoAnalysisWaitOnHome')));
    await settle(tester);

    expect(rig.stack, ['shell(/home)']);
  }, variant: phones);

  testWidgets('홈으로 나가는 중에 올리기에 실패하면 홈 카드가 이어받는다', (tester) async {
    final rig = await openUploading(tester);

    await tester.tap(find.byKey(const Key('photoAnalysisWaitOnHome')));
    await tester.pump(const Duration(milliseconds: 50));
    rig.upload.fail(
      const NetworkException(
        type: NetworkExceptionType.badResponse,
        statusCode: 409,
        code: 'DUPLICATE_PHOTO',
        message: '이미 등록한 사진이에요.',
      ),
    );
    await settle(tester);

    expect(rig.stack, ['shell(/home)']);
    expect(
      rig.container.read(photoUploadTaskProvider).phase,
      PhotoUploadTaskPhase.failed,
    );
  }, variant: phones);

  testWidgets('다른 화면에 가려진 동안 온 분석 결과는 돌아왔을 때 연다', (tester) async {
    final rig = await openUploading(tester);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);

    rig.upload.complete();
    await settle(tester);
    rig.progress.add(searching);
    await settle(tester);
    expect(rig.stack.last, MatchRouteLocations.detail('match-1'));

    rig.router.pop();
    await settle(tester);
    // 가려진 동안에는 상태 확인도 멈춰 있을 수 있어 한 번 더 보낸다.
    rig.progress.add(searching);
    await settle(tester);

    expect(find.byType(PhotoAnalysisScreen), findsNothing);
    expect(rig.stack.last, AppRoutes.photoRecord);
  }, variant: phones);

  testWidgets('다른 화면에 가려진 동안 올리기에 실패하면 돌아왔을 때 알린다', (tester) async {
    final rig = await openUploading(tester);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);

    rig.upload.fail(
      const NetworkException(
        type: NetworkExceptionType.badResponse,
        statusCode: 409,
        code: 'DUPLICATE_PHOTO',
        message: '이미 등록한 사진이에요.',
      ),
    );
    await settle(tester);
    expect(rig.stack.last, MatchRouteLocations.detail('match-1'));

    rig.router.pop();
    await settle(tester);

    expect(rig.stack.last, AppRoutes.photoUploadFailure);
  }, variant: phones);

  testWidgets('매칭 공개 화면을 나가는 중에 응답이 와도 상세를 열지 않는다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(rig.router.push(MatchRouteLocations.reveal('match-1')));
    await settle(tester);
    rig.viewedGate = Completer();
    await tester.tap(find.text('두 장면이 닮은 이유 보기').hitTestable());
    await tester.pump(const Duration(milliseconds: 50));

    rig.router.pop();
    await tester.pump(const Duration(milliseconds: 100));
    rig.viewedGate!.complete();
    await settle(tester);

    expect(rig.stack, ['shell(/home)']);
  }, variant: phones);

  testWidgets('숨기는 중에 돌아가면 다른 탭으로 옮기지 않는다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);
    rig.hideGate = Completer();
    await tester.tap(find.byTooltip('더보기'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('hideMatch')));
    await settle(tester);

    rig.router.pop();
    await tester.pump(const Duration(milliseconds: 100));
    rig.hideGate!.complete();
    await settle(tester);

    expect(rig.stack, ['shell(/home)']);
  }, variant: phones);

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip('더보기').hitTestable());
    await settle(tester);
  }

  testWidgets('숨기는 중에 더보기를 다시 열어도 끝나면 순간들로 간다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);
    rig.hideGate = Completer();
    await openMenu(tester);
    await tester.tap(find.byKey(const Key('hideMatch')));
    await settle(tester);
    await openMenu(tester);

    rig.hideGate!.complete();
    await settle(tester);

    expect(rig.stack, ['shell(/moments)']);
    expect(find.byKey(const Key('hideMatch')), findsNothing);
  }, variant: phones);

  testWidgets('숨기는 중에 평가 화면을 열었으면 거기에 둔다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);
    rig.hideGate = Completer();
    await openMenu(tester);
    await tester.tap(find.byKey(const Key('hideMatch')));
    await settle(tester);
    await tester.tap(find.text('두 장면이 닮아 보이나요?'));
    await settle(tester);
    final opened = rig.stack;
    expect(opened, hasLength(3));
    // 평가 화면 위에 창이 떠 있어도 그 창은 상세 화면의 것이 아니다.
    await openMenu(tester);

    rig.hideGate!.complete();
    await settle(tester);

    expect(rig.stack, opened);
  }, variant: phones);

  Future<void> confirmBlock(WidgetTester tester, AppRig rig) async {
    await tester.tap(find.byTooltip('더보기'));
    await settle(tester);
    rig.safety.blockGate = Completer();
    await tester.tap(find.text('익명 사용자 차단'));
    await settle(tester);
    await tester.tap(find.text('차단하기'));
    await settle(tester);
  }

  testWidgets('차단하는 중에 더보기를 다시 열어도 끝나면 순간들로 간다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);
    await confirmBlock(tester, rig);
    await openMenu(tester);

    rig.safety.blockGate!.complete();
    await settle(tester);

    expect(rig.stack, ['shell(/moments)']);
  }, variant: phones);

  testWidgets('차단하는 중에 화면을 나가도 실패하면 알린다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await settle(tester);
    await confirmBlock(tester, rig);

    rig.router.pop();
    await settle(tester);
    rig.safety.blockGate!.completeError(
      const NetworkException(
        type: NetworkExceptionType.receiveTimeout,
        message: '응답 시간 초과',
      ),
    );
    await settle(tester, 500);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(rig.stack, ['shell(/home)']);
  });

  testWidgets('차단하는 중에 엽서함으로 돌아가도 끝나면 그 사람의 엽서가 사라진다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.postcards);
    unawaited(rig.router.push('/postcards/received-1'));
    await settle(tester);
    await confirmBlock(tester, rig);

    rig.router.pop();
    await settle(tester);
    expect(find.textContaining('안녕하세요'), findsOneWidget);
    rig.postcards.received.clear();
    rig.safety.blockGate!.complete();
    await settle(tester);

    expect(find.textContaining('안녕하세요'), findsNothing);
  });

  testWidgets('새 매칭을 보는 사이 연결이 끊겨도 홈의 내용이 남는다', (tester) async {
    final rig = await pumpAppRig(tester, AppRoutes.home);
    expect(find.text('아침 바다'), findsWidgets);

    unawaited(rig.router.push(MatchRouteLocations.detail('match-1')));
    await tester.pump();
    rig.home.offline = true;
    await settle(tester);
    rig.router.pop();
    await settle(tester);

    expect(find.text('아침 바다'), findsWidgets);
  });
}
