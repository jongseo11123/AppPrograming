import 'package:flutter/material.dart';

import '../models/member.dart';
import '../models/member_store.dart';
import '../models/pt_session.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/app_controls.dart';
import '../widgets/record_sheets.dart';
import 'add_member_screen.dart';
import 'home_view.dart';
import 'member_detail_screen.dart';
import 'schedule_view.dart';

/// 트레이너 화면. 하단 바로 세 탭을 오간다.
/// 홈 탭: 오늘 수업과 챙길 회원.
/// 회원 탭: 회원 목록, 이름 검색, 회원 추가.
/// 일정 탭: 오늘부터의 PT 일정, 일정 추가.
class TrainerHomeScreen extends StatefulWidget {
  const TrainerHomeScreen({super.key, required this.store});

  final MemberStore store;

  @override
  State<TrainerHomeScreen> createState() => _TrainerHomeScreenState();
}

class _TrainerHomeScreenState extends State<TrainerHomeScreen> {
  final _search = TextEditingController();
  String _query = '';

  /// 0: 홈, 1: 회원, 2: 일정.
  int _tab = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openAddMember() async {
    // 남아 있는 안내가 다음 화면의 저장 버튼을 가리지 않게 먼저 치운다.
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final added = await Navigator.of(context).push<Member>(
      MaterialPageRoute(builder: (_) => AddMemberScreen(store: widget.store)),
    );
    if (added == null || !mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${added.name} 회원을 추가했어요')));
  }

  void _openDetail(Member member) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemberDetailScreen(store: widget.store, member: member),
      ),
    );
  }

  Future<void> _openAddSession() async {
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    final members = widget.store.members;
    if (members.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('회원 탭에서 회원을 먼저 추가해 주세요')),
      );
      return;
    }
    final session = await showSessionSheet(context, members);
    if (session != null) widget.store.addSession(session);
  }

  void _deleteSession(PtSession session) {
    widget.store.removeSession(session);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${session.member.name} 회원 일정을 지웠어요'),
          action: SnackBarAction(
            label: '되돌리기',
            onPressed: () => widget.store.addSession(session),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 홈 탭에는 추가 버튼이 없다.
          if (_tab != 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSize.page,
                8,
                AppSize.page,
                10,
              ),
              child: _tab == 1
                  ? PrimaryButton(
                      label: '회원 추가',
                      icon: Icons.add,
                      onPressed: _openAddMember,
                    )
                  : PrimaryButton(
                      label: '일정 추가',
                      icon: Icons.add,
                      onPressed: _openAddSession,
                    ),
            ),
          _TabBar(
            index: _tab,
            onChanged: (i) {
              ScaffoldMessenger.of(context).removeCurrentSnackBar();
              setState(() => _tab = i);
            },
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        // 저장소가 바뀔 때마다(회원·기록·일정 추가/삭제) 다시 그린다.
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            if (_tab == 0) {
              return HomeView(
                store: widget.store,
                onOpenMember: _openDetail,
                onToggleDone: widget.store.toggleSessionDone,
              );
            }
            if (_tab == 2) {
              return ScheduleView(
                store: widget.store,
                onOpenMember: _openDetail,
                onDelete: _deleteSession,
                onToggleDone: widget.store.toggleSessionDone,
              );
            }
            final members = widget.store.members;
            final todayCount = widget.store.recordedTodayCount;
            final found = members
                .where((m) => m.name.contains(_query))
                .toList();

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
                      const Text('내 회원', style: AppText.display),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          todayCount > 0
                              ? '${members.length}명, 오늘 기록 $todayCount명'
                              : '${members.length}명',
                          style: AppText.body.copyWith(color: AppColors.sub),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSize.page),
                  child: TextField(
                    key: const Key('member-search'),
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v.trim()),
                    style: AppText.body,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: '이름으로 찾기',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.sub,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: '검색어 지우기',
                              icon: const Icon(
                                Icons.close,
                                color: AppColors.sub,
                              ),
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                ),
                Expanded(child: _buildGrid(members, found)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGrid(List<Member> members, List<Member> found) {
    if (members.isEmpty) {
      return const EmptyNote(
        title: '아직 회원이 없어요',
        body: '아래 버튼으로 첫 회원을 추가해 주세요.',
      );
    }
    if (found.isEmpty) {
      return EmptyNote(
        title: '"$_query" 회원을 못 찾았어요',
        body: '이름을 다시 확인하거나, 새 회원으로 추가해 주세요.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSize.page, 14, AppSize.page, 16),
      children: [
        const Hairline(),
        for (final m in found) ...[
          _MemberRow(
            key: ValueKey(m.id),
            member: m,
            onTap: () => _openDetail(m),
          ),
          const Hairline(),
        ],
      ],
    );
  }
}

/// 트레이너 화면 맨 아래의 탭 바: 홈 / 회원 / 일정.
class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  Widget _item(int i, String label, IconData icon, IconData iconOn) {
    final on = i == index;
    final color = on ? AppColors.ink : AppColors.sub;
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: InkWell(
          onTap: () => onChanged(i),
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 4,
                  color: on ? AppColors.accent : AppColors.ground,
                ),
                const SizedBox(height: 5),
                Icon(on ? iconOn : icon, size: 24, color: color),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppText.caption.copyWith(
                    color: color,
                    fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ground,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Hairline(),
            Row(
              children: [
                _item(0, '홈', Icons.home_outlined, Icons.home),
                _item(1, '회원', Icons.people_outline, Icons.people),
                _item(2, '일정', Icons.event_outlined, Icons.event),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 회원 한 명의 줄: 이름, 목표, 몸 상태, 남은 PT, 오늘 기록 여부.
class _MemberRow extends StatelessWidget {
  const _MemberRow({super.key, required this.member, required this.onTap});

  final Member member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final workouts = member.workoutCountOn(today());
    final meals = member.mealCountOn(today());
    final isToday = workouts + meals > 0;
    final last = member.lastRecordDate;
    final status = isToday
        ? [
            if (workouts > 0) '운동 $workouts',
            if (meals > 0) '식단 $meals',
          ].join(', ')
        : last == null
        ? '기록 없음'
        : '마지막 기록 ${relativeDay(last)}';

    return Semantics(
      button: true,
      label:
          '${member.name}, 목표 ${member.goal}, '
          '${member.ptLeft == null ? '' : '남은 PT ${member.ptLeft}회, '}'
          '${member.condition.isEmpty ? '' : '몸 상태 ${member.condition}, '}'
          '${isToday ? '오늘 $status' : status}',
      child: InkWell(
        onTap: onTap,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: AppText.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        member.goal,
                        style: AppText.sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (member.condition.isNotEmpty)
                        Text(
                          member.condition,
                          style: AppText.sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      isToday ? '오늘 $status' : status,
                      style: isToday
                          ? AppText.label.copyWith(color: AppColors.accentInk)
                          : AppText.sub,
                    ),
                    if (member.ptLeft case final left?) ...[
                      const SizedBox(height: 4),
                      Text('PT $left회', style: AppText.row),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
