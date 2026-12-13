import 'package:flutter/material.dart';

import '../models/member.dart';
import '../models/member_store.dart';
import '../models/pt_session.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/app_controls.dart';
import '../widgets/record_views.dart';

/// 트레이너의 일정 탭: 오늘부터의 PT 일정을 날짜별로 모아 본다.
/// 일정 하나는 시각이 앞에 오는 한 줄이고, 누르면 회원 상세로 간다.
class ScheduleView extends StatelessWidget {
  const ScheduleView({
    super.key,
    required this.store,
    required this.onOpenMember,
    required this.onDelete,
    required this.onToggleDone,
  });

  final MemberStore store;
  final ValueChanged<Member> onOpenMember;
  final ValueChanged<PtSession> onDelete;
  final ValueChanged<PtSession> onToggleDone;

  @override
  Widget build(BuildContext context) {
    // 지난 날짜의 일정은 보여 주지 않는다. 오늘 일정은 시각이 지나도 남긴다.
    final upcoming = store.sessions
        .where((s) => !s.start.isBefore(today()))
        .toList();
    final todayCount = upcoming
        .where((s) => isSameDay(s.start, today()))
        .length;
    final doneToday = upcoming
        .where((s) => s.done && isSameDay(s.start, today()))
        .length;
    final days = groupByDate(upcoming, (s) => s.start).reversed.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TopBar(backLabel: '처음 화면으로'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.page),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('일정', style: AppText.display),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  doneToday > 0
                      ? '오늘 수업 $todayCount건, 완료 $doneToday건'
                      : '오늘 수업 $todayCount건',
                  style: AppText.body.copyWith(color: AppColors.sub),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: upcoming.isEmpty
              ? const EmptyNote(
                  title: '잡힌 일정이 없어요',
                  body: '아래 버튼으로 회원의 PT 일정을 추가해 주세요.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.page,
                    0,
                    AppSize.page,
                    24,
                  ),
                  children: [
                    for (final day in days)
                      DayBlock(
                        date: day.key,
                        trailing: '${day.value.length}건',
                        children: [
                          for (final session in day.value)
                            SwipeToDelete(
                              key: ObjectKey(session),
                              onDelete: () => onDelete(session),
                              child: SessionTile(
                                session: session,
                                onTap: () => onOpenMember(session.member),
                                onToggleDone: () => onToggleDone(session),
                              ),
                            ),
                        ],
                      ),
                    const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Text('일정을 왼쪽으로 밀면 지워져요', style: AppText.sub),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// 일정 한 건 (일정 탭과 홈 탭에서 함께 쓴다): 시작 시각, 회원 이름, 메모, 지난번에 한 운동, 수업 완료 체크.
class SessionTile extends StatelessWidget {
  const SessionTile({
    super.key,
    required this.session,
    required this.onTap,
    required this.onToggleDone,
  });

  final PtSession session;
  final VoidCallback onTap;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final member = session.member;
    final lastWorkout = member.lastWorkoutSummary;
    final done = session.done;
    // 끝난 수업은 글자를 옅게 해서 남은 수업이 먼저 보이게 한다.
    final main = done ? AppColors.sub : AppColors.ink;

    return Material(
      color: AppColors.ground,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatTime(session.start),
                        style: AppText.figure.copyWith(color: main),
                      ),
                      Text(
                        member.name,
                        style: AppText.row.copyWith(color: main),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (session.memo.isNotEmpty)
                        Text(session.memo, style: AppText.sub),
                      if (lastWorkout != null)
                        Text('지난 운동 $lastWorkout', style: AppText.sub),
                      if (done)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            member.ptLeft == null
                                ? '수업 완료'
                                : '수업 완료, 남은 PT ${member.ptLeft}회',
                            style: AppText.label.copyWith(
                              color: AppColors.accentInk,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: done ? '수업 완료 취소' : '수업 완료',
                onPressed: onToggleDone,
                icon: Icon(
                  done ? Icons.check_box : Icons.check_box_outline_blank,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
