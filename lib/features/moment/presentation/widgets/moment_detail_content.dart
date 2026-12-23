import 'package:dalm/core/widgets/dalm_word_text.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_photo_fade.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/moment_status.dart';
import '../../domain/entities/moment_summary.dart';

/// 나의 순간 상세: 사진을 화면 폭 가득 4:5로 깔고, 아래쪽이 먹색 바탕으로
/// 스며들게 한 뒤 그 위에 날짜·제목·진행 표시·탐색 정보를 흰 글씨로 얹는다.
///
/// 탐색 중, 발견, 지나간 순간 세 상태가 같은 틀을 쓴다.
class MomentDetailContent extends StatelessWidget {
  const MomentDetailContent({super.key, required this.moment});

  final MomentSummary moment;

  /// 사진 아래쪽 어둠 위로 날짜와 제목을 겹쳐 올리는 높이.
  static const double _overlap = 120;

  static final _soft = DalmColors.textInverse.withValues(alpha: .72);
  static final _line = DalmColors.textInverse.withValues(alpha: .18);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final photoHeight = constraints.maxWidth * 5 / 4;
        return SingleChildScrollView(
          child: Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: photoHeight,
                child: _Photo(moment: moment),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  photoHeight - _overlap,
                  20,
                  40 + bottomInset,
                ),
                child: _Body(moment: moment),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.moment});

  final MomentSummary moment;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: AuthenticatedNetworkImageProvider(
            moment.imageUrl,
            size: DalmImageSize.medium,
          ),
          fit: BoxFit.cover,
          semanticLabel:
              moment.aiTitle ?? context.l10n.momentDetailPhotoSemantics,
          frameBuilder: dalmPhotoFade,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: DalmColors.textInverse.withValues(alpha: .08),
            child: Center(
              child: TextButton(
                onPressed: AuthenticatedNetworkImageProvider.retryFailed,
                style: TextButton.styleFrom(
                  foregroundColor: MomentDetailContent._soft,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.photo,
                      semanticLabel: context.l10n.commonPhotoLoadFailed,
                    ),
                    const SizedBox(height: 4),
                    Text(context.l10n.commonRetry),
                  ],
                ),
              ),
            ),
          ),
        ),
        // 위쪽은 앱 바 글씨가 읽히도록 살짝, 아래쪽은 바탕색으로 완전히 스며들게.
        // 사진을 받지 못했을 때 아래의 '다시 시도'가 눌리도록 터치는 지나가게 한다.
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  DalmColors.primaryAction.withValues(alpha: .5),
                  DalmColors.primaryAction.withValues(alpha: 0),
                ],
                stops: const [0, .24],
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  DalmColors.primaryAction,
                  DalmColors.primaryAction.withValues(alpha: .86),
                  DalmColors.primaryAction.withValues(alpha: 0),
                ],
                stops: const [0, .18, .56],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.moment});

  final MomentSummary moment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = moment.status;
    final currentDay = (7 - (moment.remainingDays ?? 0) + 1).clamp(1, 7);
    final dateTime = _dateTime(l10n, moment.registeredAt);
    final meta = switch (status) {
      MomentStatus.searching => l10n.momentDetailMetaSearching(
        dateTime,
        currentDay,
      ),
      MomentStatus.matched => l10n.momentDetailMetaFound(dateTime),
      MomentStatus.expired ||
      MomentStatus.hidden => l10n.momentDetailMetaPast(dateTime),
    };
    final headline = switch (status) {
      MomentStatus.searching => _searchingHeadline(l10n, moment.aiTitle),
      MomentStatus.expired => l10n.momentDetailExpiredHeadline,
      MomentStatus.matched ||
      MomentStatus.hidden => moment.aiTitle ?? l10n.momentKeptFallbackTitle,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          meta,
          style: DalmTypography.caption.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: DalmColors.textInverse.withValues(alpha: .86),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          headline,
          style: DalmTypography.title.copyWith(
            fontSize: 24,
            height: 1.35,
            color: DalmColors.textInverse,
          ),
        ),
        const SizedBox(height: 24),
        ...switch (status) {
          MomentStatus.searching => [
            Semantics(
              label: l10n.momentDetailProgressSemantics(currentDay),
              child: DalmProgressIndicator.daily(
                currentDay: currentDay,
                onDark: true,
              ),
            ),
            const SizedBox(height: 24),
            _Rows([
              (l10n.momentDetailRowPeriod, l10n.momentDetailRowPeriodRecent),
              (l10n.momentDetailRowStatus, l10n.momentDetailRowStatusComparing),
            ]),
            _Note(l10n.momentDetailPrivacyNote),
          ],
          MomentStatus.matched => [
            DalmWordText(
              l10n.momentDetailMatchedBody,
              style: DalmTypography.body.copyWith(
                fontSize: 14,
                height: 1.5,
                color: MomentDetailContent._soft,
              ),
            ),
            const SizedBox(height: 24),
            _Rows([
              (l10n.momentDetailRowPeriod, l10n.momentDetailRowPeriodMatched),
              (l10n.momentDetailRowStatus, l10n.momentDetailRowStatusFound),
            ]),
            _Note(l10n.momentDetailPrivacyNote),
          ],
          MomentStatus.hidden => [
            DalmWordText(
              l10n.momentUnmatchedStillYours,
              style: DalmTypography.body.copyWith(
                fontSize: 14,
                height: 1.5,
                color: MomentDetailContent._soft,
              ),
            ),
            _Note(l10n.momentDetailPrivacyNote, top: 24),
          ],
          MomentStatus.expired => [
            Semantics(
              label: l10n.momentDetailExpiredProgressSemantics,
              child: const DalmProgressIndicator.daily(
                currentDay: 7,
                isComplete: true,
                onDark: true,
              ),
            ),
            const SizedBox(height: 24),
            _Rows([
              (l10n.momentDetailRowResult, l10n.momentDetailRowResultUnmatched),
            ]),
            const SizedBox(height: 16),
            DalmWordText(
              l10n.momentDetailExpiredStillYours,
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textInverse,
              ),
            ),
            _Note(l10n.momentDetailExpiredArchivedNote, top: 8),
          ],
        },
      ],
    );
  }

  static String _dateTime(AppLocalizations l10n, DateTime date) {
    final local = date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return l10n.momentDetailDateTime(
      '${local.month}',
      local.day,
      '$hour:$minute',
    );
  }

  static String _searchingHeadline(AppLocalizations l10n, String? aiTitle) {
    final title = aiTitle?.trim();
    if (title == null || title.isEmpty) {
      return l10n.momentDetailSearchingHeadline;
    }
    // 서버가 준 제목이 이미 한국어 문장으로 끝나면 그대로 보여 준다.
    if (title.endsWith('요.') || title.endsWith('요')) return title;
    // 한국어에서는 제목 끝 글자의 받침에 따라 조사(을/를)가 달라진다.
    // 다른 언어는 두 문구가 같다.
    final last = title.runes.last;
    final hasFinalConsonant =
        last >= 0xAC00 && last <= 0xD7A3 && (last - 0xAC00) % 28 != 0;
    return hasFinalConsonant
        ? l10n.momentDetailSearchingHeadlineTitledEul(title)
        : l10n.momentDetailSearchingHeadlineTitledReul(title);
  }
}

/// 카드 없이 옅은 흰 선으로만 나눈 정보 줄.
class _Rows extends StatelessWidget {
  const _Rows(this.rows);

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(color: MomentDetailContent._line);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, (label, value)) in rows.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: line,
                bottom: index == rows.length - 1 ? line : BorderSide.none,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: DalmTypography.body.copyWith(
                      fontSize: 14,
                      color: MomentDetailContent._soft,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      style: DalmTypography.bodyBold.copyWith(
                        color: DalmColors.textInverse,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.top = 14});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Text(
        text,
        style: DalmTypography.caption.copyWith(
          height: 1.4,
          color: MomentDetailContent._soft,
        ),
      ),
    );
  }
}
