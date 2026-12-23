import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_app_bar.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/features/photo/presentation/widgets/upload/photo_source_options.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// 오늘의 사진을 등록하는 화면.
///
/// 오늘 탭에서는 창으로 고르고, 다른 사진을 다시 골라야 할 때(올리지 못한 사진,
/// 받아들여지지 않은 사진)는 이 화면으로 온다. 오늘 탭과 같은 그림과 글을 쓴다.
class PhotoUploadScreen extends StatelessWidget {
  const PhotoUploadScreen({super.key, required this.onPicked});

  /// 찍었거나 고른 사진의 파일 경로를 받는다.
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DalmColors.background,
      extendBodyBehindAppBar: true,
      appBar: DalmAppBar(
        title: l10n.commonTodaysPhoto,
        showBackButton: true,
        backgroundColor: Colors.transparent,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/images/home_morning.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          // 앱 바 뒤까지 그리는 화면이라 이 값에 앱 바 높이가 들어 있다.
                          MediaQuery.paddingOf(context).top + 120,
                          20,
                          32,
                        ),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: DalmWordText(
                            l10n.homeTodayPrompt,
                            style: DalmTypography.display.copyWith(
                              color: DalmColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                      child: PhotoSourceOptions(onPicked: onPicked),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
