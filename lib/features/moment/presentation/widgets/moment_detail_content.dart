import 'package:flutter/material.dart';

import '../../../../app/theme/dalm_colors.dart';
import '../../../../app/theme/dalm_typography.dart';
import '../../../../core/widgets/authenticated_network_image_provider.dart';
import '../../../../core/widgets/dalm_progress_indicator.dart';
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
          image: AuthenticatedNetworkImageProvider(moment.imageUrl),
          fit: BoxFit.cover,
          semanticLabel: moment.aiTitle ?? '내가 남긴 사진',
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: DalmColors.textInverse.withValues(alpha: .08),
            child: Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: MomentDetailContent._soft,
                semanticLabel: '사진을 불러오지 못했습니다',
              ),
            ),
          ),
        ),
        // 위쪽은 앱 바 글씨가 읽히도록 살짝, 아래쪽은 바탕색으로 완전히 스며들게.
        DecoratedBox(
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
        DecoratedBox(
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
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.moment});

  final MomentSummary moment;

  @override
  Widget build(BuildContext context) {
    final status = moment.status;
    final currentDay = (7 - (moment.remainingDays ?? 0) + 1).clamp(1, 7);
    final state = switch (status) {
      MomentStatus.searching => '탐색 중 $currentDay일째',
      MomentStatus.matched => '발견',
      MomentStatus.expired || MomentStatus.hidden => '지나간 순간 · 7일 탐색',
    };
    final headline = switch (status) {
      MomentStatus.searching => _searchingHeadline(moment.aiTitle),
      MomentStatus.expired => '이번에는 평행한 순간을\n만나지 못했어요.',
      MomentStatus.matched ||
      MomentStatus.hidden => moment.aiTitle ?? '기억에 남겨둔 순간',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_dateTime(moment.registeredAt)} · $state',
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
              label: '7일 탐색 중 $currentDay일 차',
              child: DalmProgressIndicator.daily(
                currentDay: currentDay,
                onDark: true,
              ),
            ),
            const SizedBox(height: 24),
            const _Rows([('탐색 기간', '최근 7일'), ('탐색 상태', '구도 · 빛 · 분위기 비교 중')]),
            const _Note('사진의 촬영 정보는 상대에게 공개되지 않아요.'),
          ],
          MomentStatus.matched => [
            Text(
              '당신이 남긴 사진이 닮은 장면과 이어졌어요.',
              style: DalmTypography.body.copyWith(
                fontSize: 14,
                height: 1.5,
                color: MomentDetailContent._soft,
              ),
            ),
            const SizedBox(height: 24),
            const _Rows([('탐색 기간', '매칭 완료'), ('탐색 상태', '닮은 장면 발견')]),
            const _Note('사진의 촬영 정보는 상대에게 공개되지 않아요.'),
          ],
          MomentStatus.hidden => [
            Text(
              '연결되지 않은 사진도 당신의 하루로 계속 남아 있어요.',
              style: DalmTypography.body.copyWith(
                fontSize: 14,
                height: 1.5,
                color: MomentDetailContent._soft,
              ),
            ),
            const _Note('사진의 촬영 정보는 상대에게 공개되지 않아요.', top: 24),
          ],
          MomentStatus.expired => [
            Semantics(
              label: '7일 탐색 종료, 매칭되지 않음',
              child: const DalmProgressIndicator.daily(
                currentDay: 7,
                isComplete: true,
                onDark: true,
              ),
            ),
            const SizedBox(height: 24),
            const _Rows([('탐색 결과', '매칭되지 않음')]),
            const SizedBox(height: 16),
            Text(
              '그래도 이 장면은 당신의 하루로 남아 있어요.',
              style: DalmTypography.bodyBold.copyWith(
                color: DalmColors.textInverse,
              ),
            ),
            const _Note('순간들의 지나간 순간에 보관됐어요.', top: 8),
          ],
        },
      ],
    );
  }

  static String _dateTime(DateTime date) {
    final local = date.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.month}월 ${local.day}일 $hour:$minute';
  }

  static String _searchingHeadline(String? aiTitle) {
    final title = aiTitle?.trim();
    if (title == null || title.isEmpty) return '당신이 남긴 순간과\n닮은 장면을 찾고 있어요.';
    if (title.endsWith('요.') || title.endsWith('요')) return title;
    final last = title.runes.last;
    final hasFinalConsonant =
        last >= 0xAC00 && last <= 0xD7A3 && (last - 0xAC00) % 28 != 0;
    return '$title${hasFinalConsonant ? '을' : '를'}\n닮은 장면을 찾고 있어요.';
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
