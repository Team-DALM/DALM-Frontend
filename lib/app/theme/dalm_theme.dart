import 'package:flutter/material.dart';

import 'dalm_colors.dart';
import 'dalm_line.dart';
import 'dalm_typography.dart';

import 'package:dalm/app/theme/dalm_radius.dart';

abstract final class DalmTheme {
  /// 누르는 동안 줄 위에 아주 옅게 깔리는 색.
  static const pressed = Color(0x0D11141B);

  /// 아이콘과 글씨만 있는 버튼은 바탕을 칠하지 않고, 누르는 동안 흐려진다.
  static Widget _fadeWhilePressed(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => AnimatedOpacity(
    opacity: states.contains(WidgetState.pressed) ? .4 : 1,
    duration: states.contains(WidgetState.pressed)
        ? Duration.zero
        : const Duration(milliseconds: 180),
    child: child,
  );

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: DalmColors.secondaryAction,
      brightness: Brightness.light,
      surface: DalmColors.surface,
      error: DalmColors.destructive,
      outlineVariant: DalmColors.warmBorder,
    );

    return ThemeData(
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      highlightColor: pressed,
      fontFamily: DalmTypography.pretendard,
      scaffoldBackgroundColor: DalmColors.background,
      colorScheme: colorScheme,
      dividerColor: DalmLine.side.color,
      dividerTheme: DividerThemeData(
        color: DalmLine.side.color,
        thickness: DalmLine.side.width,
      ),
      textTheme:
          const TextTheme(
            headlineMedium: DalmTypography.serifDisplay,
            headlineSmall: DalmTypography.serifHeadline,
            titleMedium: DalmTypography.title,
            bodyMedium: DalmTypography.body,
            labelLarge: DalmTypography.button,
            bodySmall: DalmTypography.caption,
          ).apply(
            bodyColor: DalmColors.textPrimary,
            displayColor: DalmColors.textPrimary,
          ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: DalmColors.primaryAction,
          foregroundColor: DalmColors.textInverse,
          textStyle: DalmTypography.button,
          shape: DalmRadius.buttonShape,
        ),
      ),
      textButtonTheme: const TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.fromMap({
            WidgetState.disabled: DalmColors.textDisabled,
            WidgetState.any: DalmColors.secondaryAction,
          }),
          overlayColor: WidgetStatePropertyAll(Colors.transparent),
          foregroundBuilder: _fadeWhilePressed,
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: WidgetStatePropertyAll(Colors.transparent),
          foregroundBuilder: _fadeWhilePressed,
        ),
      ),
      // 길게 눌러도 이름표가 뜨지 않게 한다. 화면 읽기에서는 그대로 읽힌다.
      tooltipTheme: const TooltipThemeData(
        triggerMode: TooltipTriggerMode.manual,
      ),
      dialogTheme: const DialogThemeData(barrierColor: DalmColors.overlay),
      // 화면 폭을 꽉 채우는 띠 대신, 아래쪽에 떠 있는 작은 카드로 알린다.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: DalmColors.textInk,
        shape: DalmRadius.buttonShape,
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        contentTextStyle: DalmTypography.body.copyWith(
          fontWeight: FontWeight.w500,
          color: DalmColors.textInverse,
        ),
        actionTextColor: DalmColors.emotionalAccent,
      ),
    );
  }
}
