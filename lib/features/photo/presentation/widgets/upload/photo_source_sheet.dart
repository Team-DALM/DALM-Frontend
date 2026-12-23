import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_source_options.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// 카메라와 앨범 중 고르는 창을 연다. 사진을 받으면 창을 닫고 파일 경로를 돌려준다.
///
/// 카메라나 앨범을 취소하고 돌아오면 창은 그대로 있어 다른 방법을 바로 고를 수 있다.
Future<String?> showPhotoSourceSheet(BuildContext context) =>
    showDalmSheet<String>(
      context,
      useRootNavigator: true,
      builder: (context) => DalmSheetFrame(
        title: context.l10n.commonTodaysPhoto,
        children: [
          const SizedBox(height: 6),
          PhotoSourceOptions(
            onPicked: (path) {
              // 이미 닫히는 중이면 아래 화면까지 닫지 않는다.
              if (ModalRoute.of(context)?.isCurrent ?? false) {
                Navigator.of(context).pop(path);
              }
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
