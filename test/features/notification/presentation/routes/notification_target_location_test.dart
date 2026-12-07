import 'package:dalm/app/router/app_routes.dart';
import 'package:dalm/features/notification/presentation/routes/notification_target_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('알림과 데이터 푸시에서 대상 ID로 상세 경로를 찾는다', () {
    expect(
      notificationDataTargetLocation(type: 'MATCHED', targetId: ' match-id '),
      '/matches/match-id',
    );
    expect(
      notificationDataTargetLocation(
        type: '',
        targetType: 'POSTCARD',
        targetId: 'postcard-id',
      ),
      '/postcards/postcard-id',
    );
  });

  test('대상 ID가 없는 기존 알림은 관련 목록을 연다', () {
    expect(
      notificationDataTargetLocation(type: 'MATCHED', targetId: null),
      AppRoutes.moments,
    );
    expect(
      notificationDataTargetLocation(type: 'POSTCARD_RECEIVED', targetId: ' '),
      AppRoutes.postcards,
    );
  });
}
