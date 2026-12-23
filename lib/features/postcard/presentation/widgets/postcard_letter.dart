import 'package:dalm/core/formatters/dalm_date.dart';
import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:dalm/l10n/l10n.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../match/domain/entities/match_detail.dart';
import '../../domain/postcard_repository.dart';
import '../postcard_language.dart';
import 'postcard_paper.dart';

/// 편지지에 쓰는 본문 글씨.
final postcardLetterStyle = DalmTypography.postcardBody.copyWith(
  fontSize: 20,
  height: 1.9,
  color: DalmColors.textInk,
);

/// `12월 21일 오전 11:48`. 올해가 아니면 해도 적는다.
String postcardTimestamp(BuildContext context, DateTime sentAt) {
  final when = sentAt.toLocal();
  final date = when.year == DateTime.now().year
      ? dalmMonthDay(when)
      : dalmYearMonthDay(when);
  final time = MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay.fromDateTime(when),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '$date $time';
}

/// 편지지 위쪽에 놓는 나와 상대의 장면.
///
/// [match]를 아직 받지 못했으면 종이색 자리만 두고, 사진이 지워졌거나 받지 못했으면
/// 그 자리에 표시를 남긴다.
class PostcardLetterPhotos extends StatelessWidget {
  const PostcardLetterPhotos({
    super.key,
    required this.match,
    this.fallbackUrl,
  });

  final MatchDetail? match;

  /// 매칭을 알 수 없는 엽서에서 대신 보여 줄 사진.
  final String? fallbackUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final match = this.match;
    final fallbackUrl = this.fallbackUrl;
    if (match == null && fallbackUrl != null) {
      return Padding(
        padding: const EdgeInsets.all(18),
        child: _image(context, fallbackUrl, null),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _photo(context, match?.myPhoto, l10n.commonMyScene)),
          const SizedBox(width: 2),
          Expanded(
            child: _photo(
              context,
              match?.partnerPhoto,
              l10n.commonStrangerScene,
            ),
          ),
        ],
      ),
    );
  }

  static const _placeholder = Color(0xFFEAE3D5);

  Widget _photo(BuildContext context, MatchPhoto? photo, String label) {
    if (photo == null) return const ColoredBox(color: _placeholder);
    if (photo.deleted) return _missing(context);
    return _image(context, photo.imageUrl, label);
  }

  Widget _image(BuildContext context, String url, String? label) => ColoredBox(
    color: _placeholder,
    child: Image(
      image: AuthenticatedNetworkImageProvider(url, size: DalmImageSize.medium),
      fit: BoxFit.cover,
      semanticLabel: label,
      frameBuilder: (context, child, frame, synchronous) => synchronous
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 240),
              child: child,
            ),
      errorBuilder: (context, _, _) => _missing(context),
    ),
  );

  // 사진 쪽이 아이콘보다 낮아지면 글 위로 삐져나오지 않게 자른다.
  Widget _missing(BuildContext context) => ClipRect(
    child: ColoredBox(
      color: _placeholder,
      child: Center(
        child: Icon(
          CupertinoIcons.photo,
          color: paperCaption,
          semanticLabel: context.l10n.commonPhotoLoadFailed,
        ),
      ),
    ),
  );
}

/// 편지지 글 쪽의 머리. 왼쪽에 이름, 오른쪽에 작은 글.
class PostcardLetterHeading extends StatelessWidget {
  const PostcardLetterHeading({
    super.key,
    required this.title,
    required this.trailing,
  });

  final String title;
  final Widget trailing;

  static const spacing = 12.0;
  static final titleStyle = DalmTypography.serifHeadline.copyWith(
    fontSize: 21,
    color: DalmColors.textPrimary,
  );
  static final trailingStyle = DalmTypography.body.copyWith(
    color: paperCaption,
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    // 이름이 길거나 글씨를 키우면 오른쪽 글을 다음 줄로 내린다.
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing,
      children: [
        Text(title, style: titleStyle),
        DefaultTextStyle.merge(style: trailingStyle, child: trailing),
      ],
    ),
  );
}

/// 엽서 본문. 번역이 있으면 번역을 먼저 보여 주고, 아래 한 줄에서 원문과 바꿔 본다.
class PostcardMessageText extends StatefulWidget {
  const PostcardMessageText({
    super.key,
    required this.postcard,
    required this.style,
    this.captionSize = 14,
    this.onRecheckTranslation,
  });

  final Postcard postcard;
  final TextStyle style;
  final double captionSize;

  /// 번역을 기다리다 멈췄을 때 다시 확인하는 행동. 아직 확인하는 중이면 없다.
  final VoidCallback? onRecheckTranslation;

  @override
  State<PostcardMessageText> createState() => _PostcardMessageTextState();
}

class _PostcardMessageTextState extends State<PostcardMessageText> {
  bool _showOriginal = false;

  @override
  Widget build(BuildContext context) {
    final postcard = widget.postcard;
    final content = postcard.isTranslated && !_showOriginal
        ? postcard.translatedContent!
        : postcard.content;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(content, style: widget.style),
        ?_translationLine(context, postcard),
      ],
    );
  }

  /// 번역 상태 한 줄. 번역이 필요 없는 엽서(보낸 엽서, 같은 언어)에는 없다.
  Widget? _translationLine(BuildContext context, Postcard postcard) {
    final l10n = context.l10n;
    final String note;
    String? action;
    VoidCallback? onAction;
    switch (postcard.translationStatus) {
      case PostcardTranslationStatus.notNeeded:
        return null;
      case PostcardTranslationStatus.pending:
        note = l10n.postcardTranslating;
        onAction = widget.onRecheckTranslation;
        if (onAction != null) action = l10n.postcardTranslationRecheck;
      case PostcardTranslationStatus.failed:
        note = l10n.postcardTranslationFailed;
      case PostcardTranslationStatus.completed:
        if (!postcard.isTranslated) return null;
        final language = postcardLanguageName(l10n, postcard.sourceLanguage);
        note = _showOriginal
            ? l10n.postcardOriginal
            : language == null
            ? l10n.postcardTranslated
            : l10n.postcardTranslatedFrom(language);
        action = _showOriginal
            ? l10n.postcardShowTranslation
            : l10n.postcardShowOriginal;
        onAction = () => setState(() => _showOriginal = !_showOriginal);
    }
    final style = DalmTypography.body.copyWith(
      fontSize: widget.captionSize,
      color: paperCaption,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: ConstrainedBox(
        // 바꿔 보기 글자는 작아도 누르는 자리는 44 높이를 둔다.
        constraints: const BoxConstraints(minHeight: 44),
        // 상태는 왼쪽, 바꿔 보기는 오른쪽 끝에 둔다. 글씨를 키우면 왼쪽 글만 줄을 바꾼다.
        child: Row(
          children: [
            Expanded(child: DalmWordText(note, style: style)),
            if (action != null && onAction != null) ...[
              const SizedBox(width: 12),
              PaperTextAction(
                label: action,
                fontSize: widget.captionSize,
                onTap: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 종이 위에 글자만 놓은 행동. 누르는 자리는 44 높이를 둔다.
class PaperTextAction extends StatelessWidget {
  const PaperTextAction({
    super.key,
    required this.label,
    required this.onTap,
    this.fontSize = 14,
  });

  final String label;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    excludeSemantics: true,
    label: label,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          alignment: Alignment.centerRight,
          child: Text(
            label,
            style: DalmTypography.body.copyWith(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: DalmColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}
