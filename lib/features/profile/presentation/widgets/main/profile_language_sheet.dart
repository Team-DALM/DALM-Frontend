import 'package:dalm/app/theme/dalm_colors.dart';
import 'package:dalm/app/theme/dalm_typography.dart';
import 'package:dalm/core/widgets/dalm_sheet.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/l10n/app_language.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 나 탭 '언어' 줄에 옅게 적는 지금 언어.
String profileLanguageValue(AppLanguage language, AppLocalizations l10n) =>
    language.nativeName ?? l10n.profileLanguageSystemValue;

/// 앱 언어를 고르는 창. 고르면 바로 그 언어로 바뀌고 닫힌다.
class ProfileLanguageSheet extends ConsumerWidget {
  const ProfileLanguageSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(appLanguageProvider);
    return DalmSheetFrame(
      title: l10n.profileLanguageTitle,
      onClose: () => Navigator.of(context).pop(),
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1),
        for (final language in AppLanguage.values)
          DalmSheetRow(
            key: Key('language-${language.name}'),
            title: language.nativeName ?? l10n.profileLanguageSystem,
            trailing: language == selected
                ? Icon(
                    CupertinoIcons.checkmark_alt,
                    size: 20,
                    color: DalmColors.textPrimary,
                    semanticLabel: l10n.commonSelected,
                  )
                : null,
            onTap: () {
              Navigator.of(context).pop();
              if (language != selected) {
                ref.read(appLanguageProvider.notifier).select(language);
              }
            },
          ),
        const SizedBox(height: 12),
        DalmWordText(
          l10n.profileLanguageServerNote,
          style: DalmTypography.caption.copyWith(
            height: 1.45,
            color: DalmColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
