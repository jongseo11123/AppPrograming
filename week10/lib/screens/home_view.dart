import 'package:flutter/material.dart';

import '../models/member.dart';
import '../models/member_store.dart';
import '../models/pt_session.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/app_controls.dart';
import 'schedule_view.dart';

/// 트레이너의 홈 탭: 오늘 할 일을 한 화면에 모아 본다.
/// 위에는 오늘 수업, 아래에는 챙길 회원(남은 PT가 적거나 기록이 뜸한 회원).
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.store,
    required this.onOpenMember,
    required this.onToggleDone,
  });

  final MemberStore store;
  final ValueChanged<Member> onOpenMember;
  final ValueChanged<PtSession> onToggleDone;

  /// 남은 PT가 이 횟수 이하면 챙길 회원으로 본다.
  static const lowPt = 3;

  /// 마지막 기록이 이 날수 이상 지났으면 챙길 회원으로 본다.
  static const quietDays = 7;

  /// 이 회원을 챙겨야 하는 이유. 없으면 빈 목록.
  static List<String> reasonsFor(Member member) {
    final left = member.ptLeft;
    final last = member.lastRecordDate;
    final quiet = last == null ? null : today().difference(dateOnly(last));
    return [
      if (left != null && left <= lowPt) '남은 PT $left회',
      if (last == null)
        '아직 기록 없음'
      else if (quiet!.inDays >= quietDays)
        '${quiet.inDays}일째 기록 없음',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final todays = store.sessions
        .where((s) => isSameDay(s.start, today()))
        .toList();
    final done = todays.where((s) => s.done).length;
    final next = store.sessions
        .where((s) => s.start.isAfter(DateTime.now()))
        .firstOrNull;
    final care = [
      for (final m in store.members)
        if (reasonsFor(m).isNotEmpty) m,
    ];
    final recorded = store.recordedTodayCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TopBar(backLabel: '처음 화면으로'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('오늘', style: AppText.display),
              Text(
                fullDay(today()),
                style: AppText.body.copyWith(color: AppColors.sub),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSize.page,
              0,
              AppSize.page,
              24,
            ),
            children: [
              _Band(
                title: '오늘 수업',
                trailing: todays.isEmpty
                    ? '0건'
                    : '${todays.length}건 중 $done건 완료',
                today: true,
              ),
              if (todays.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                  child: Text(
                    next == null
                        ? '오늘은 수업이 없어요.\n일정 탭에서 수업을 잡아 주세요.'
                        : '오늘은 수업이 없어요. 다음 수업은 '
                              '${relativeDay(next.start)} '
                              '${formatTime(next.start)} '
                              '${next.member.name} 회원이에요.',
                    style: AppText.body.copyWith(color: AppColors.sub),
                  ),
                ),
              for (final session in todays) ...[
                SessionTile(
                  session: session,
                  onTap: () => onOpenMember(session.member),
                  onToggleDone: () => onToggleDone(session),
                ),
                const Hairline(),
              ],
              if (care.isNotEmpty) ...[
                _Band(title: '챙길 회원', trailing: '${care.length}명'),
                for (final member in care) ...[
                  _CareRow(member: member, onTap: () => onOpenMember(member)),
                  const Hairline(),
                ],
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                child: Text(
                  recorded > 0
                      ? '오늘 기록한 회원은 $recorded명이에요.'
                      : '오늘 기록한 회원이 아직 없어요.',
                  style: AppText.sub,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 구역의 머리 띠. 날짜 줄과 같은 모양이다.
class _Band extends StatelessWidget {
  const _Band({
    required this.title,
    required this.trailing,
    this.today = false,
  });

  final String title;
  final String trailing;
  final bool today;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      color: today ? AppColors.tint : AppColors.field,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppText.label.copyWith(
                color: today ? AppColors.accentInk : AppColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(trailing, style: AppText.label),
        ],
      ),
    );
  }
}

/// 챙길 회원 한 줄: 이름과 챙겨야 하는 이유.
class _CareRow extends StatelessWidget {
  const _CareRow({required this.member, required this.onTap});

  final Member member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  member.name,
                  style: AppText.row,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                HomeView.reasonsFor(member).join(', '),
                style: AppText.label.copyWith(color: AppColors.accentInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
