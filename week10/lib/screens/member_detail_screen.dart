import 'package:flutter/material.dart';

import '../models/lesson_note.dart';
import '../models/meal_record.dart';
import '../models/member.dart';
import '../models/member_store.dart';
import '../models/workout_record.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/app_controls.dart';
import '../widgets/record_sheets.dart';
import '../widgets/record_views.dart';
import 'add_member_screen.dart';

/// 회원 상세 (핵심 화면): 회원 한 명의 운동 기록, 식단, 수업 기록을 탭으로 모아 본다.
/// 머리에 최근 7일이 달력 칸으로 보이고, 운동 기록은 표처럼 줄 맞춰 쌓인다. 이 화면은 넘겨받은 [member]의 기록만 읽고 쓴다.
/// [solo]면 개인회원이 자기 기록을 보는 화면이다. 수업 탭은 트레이너에게만 보인다.
class MemberDetailScreen extends StatefulWidget {
  const MemberDetailScreen({
    super.key,
    required this.store,
    required this.member,
    this.solo = false,
    this.initialTab = 0,
  });

  final MemberStore store;
  final Member member;
  final bool solo;

  /// 처음 열릴 탭 (0: 운동, 1: 식단, 2: 수업).
  final int initialTab;

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen> {
  late int _tab = widget.initialTab;

  /// 방금 저장한 운동 기록. 이 줄에 옅은 파랑이 깔렸다가 사라진다.
  Object? _fresh;

  MemberStore get _store => widget.store;
  Member get _member => widget.member;

  void _showUndo(String message, VoidCallback onUndo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: '되돌리기', onPressed: onUndo),
        ),
      );
  }

  Future<void> _edit() async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    await Navigator.of(context).push<Member>(
      MaterialPageRoute(
        builder: (_) =>
            AddMemberScreen(store: _store, solo: widget.solo, member: _member),
      ),
    );
    // 고친 이름, 색, 남은 PT 횟수가 머리 면에 바로 보이게 다시 그린다.
    if (mounted) setState(() {});
  }

  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    final ok = await showConfirmDialog(
      context,
      title: '${_member.name} 회원을 삭제할까요?',
      body: '운동 기록, 식단, 잡아 둔 PT 일정이 모두 사라지고 되돌릴 수 없어요.',
      confirmLabel: '회원 삭제',
    );
    if (!ok || !mounted) return;
    _store.removeMember(_member);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('${_member.name} 회원을 삭제했어요')),
    );
  }

  Future<void> _add() async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    if (_tab == 0) {
      final record = await showWorkoutSheet(context);
      if (record == null) return;
      _fresh = record;
      _store.addWorkout(_member, record);
    } else if (_tab == 1) {
      final record = await showMealSheet(context);
      if (record != null) _store.addMeal(_member, record);
    } else {
      final note = await showLessonSheet(context);
      if (note != null) _store.addLesson(_member, note);
    }
  }

  void _deleteWorkout(WorkoutRecord record) {
    final at = _store.removeWorkout(_member, record);
    _showUndo(
      '${record.name} 기록을 지웠어요',
      () => _store.addWorkout(_member, record, at: at),
    );
  }

  void _deleteMeal(MealRecord record) {
    final at = _store.removeMeal(_member, record);
    _showUndo(
      '${record.type.label} 식단을 지웠어요',
      () => _store.addMeal(_member, record, at: at),
    );
  }

  void _deleteLesson(LessonNote note) {
    final at = _store.removeLesson(_member, note);
    _showUndo('수업 기록을 지웠어요', () => _store.addLesson(_member, note, at: at));
  }

  /// 엿새 전부터 오늘까지, 운동이나 식단을 기록한 날인지.
  List<bool> get _week => [
    for (var i = 6; i >= 0; i--) _member.hasRecordOn(daysAgo(i)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomAction(
        child: PrimaryButton(
          label: const ['운동 기록 추가', '식단 기록 추가', '수업 기록 추가'][_tab],
          icon: Icons.add,
          onPressed: _add,
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TopBar(
              backLabel: widget.solo ? '처음 화면으로' : '회원 목록으로',
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: widget.solo ? '내 정보 수정' : '회원 정보 수정',
                    onPressed: _edit,
                    icon: const Icon(Icons.edit_outlined, color: AppColors.ink),
                  ),
                  // 개인회원 본인은 지우지 않는다.
                  if (!widget.solo)
                    IconButton(
                      tooltip: '회원 삭제',
                      onPressed: _delete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.ink,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSize.page),
              child: ListenableBuilder(
                listenable: _store,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _member.name,
                      style: AppText.display,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '목표 ${_member.goal}',
                      style: AppText.body.copyWith(color: AppColors.sub),
                    ),
                    if (_store.nextSessionFor(_member) case final next?) ...[
                      const SizedBox(height: 10),
                      Text(
                        '다음 수업 ${relativeDay(next.start)} '
                        '${formatTime(next.start)}',
                        style: AppText.label,
                      ),
                    ],
                    if (_member.ptLeft case final left?)
                      Padding(
                        padding: EdgeInsets.only(
                          top: _store.nextSessionFor(_member) == null ? 10 : 2,
                        ),
                        child: Text(
                          '남은 PT $left회',
                          style: AppText.label.copyWith(
                            color: AppColors.accentInk,
                          ),
                        ),
                      ),
                    if (_member.condition.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text('몸 상태: ${_member.condition}', style: AppText.sub),
                    ],
                    if (_member.gym.isNotEmpty ||
                        _member.trainerName.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        [
                          if (_member.gym.isNotEmpty) _member.gym,
                          if (_member.trainerName.isNotEmpty)
                            '${_member.trainerName} 트레이너',
                        ].join(', '),
                        style: AppText.sub,
                      ),
                    ],
                    if (_member.memo.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(_member.memo, style: AppText.sub),
                    ],
                    const SizedBox(height: 18),
                    WeekTicks(days: _week, labels: true),
                    const SizedBox(height: 10),
                    PickRow(
                      labels: widget.solo
                          ? const ['운동', '식단']
                          : const ['운동', '식단', '수업'],
                      index: _tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                  ],
                ),
              ),
            ),
            const Hairline(),
            Expanded(
              // 기록이 추가되거나 지워지면 다시 그린다.
              child: ListenableBuilder(
                listenable: _store,
                builder: (context, _) => switch (_tab) {
                  0 => _WorkoutList(
                    member: _member,
                    solo: widget.solo,
                    fresh: _fresh,
                    onDelete: _deleteWorkout,
                  ),
                  1 => _MealList(member: _member, onDelete: _deleteMeal),
                  _ => _LessonList(member: _member, onDelete: _deleteLesson),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutList extends StatelessWidget {
  const _WorkoutList({
    required this.member,
    required this.solo,
    required this.fresh,
    required this.onDelete,
  });

  final Member member;
  final bool solo;
  final Object? fresh;
  final ValueChanged<WorkoutRecord> onDelete;

  String _summary(List<WorkoutRecord> day) {
    final volume = day.fold<double>(0, (sum, w) => sum + w.volume);
    // 맨몸 운동만 한 날은 무게 합계 대신 종목 수를 적는다.
    return volume > 0 ? '합계 ${thousands(volume)}kg' : '${day.length}종목';
  }

  @override
  Widget build(BuildContext context) {
    if (member.workouts.isEmpty) {
      return EmptyNote(
        title: '아직 운동 기록이 없어요',
        body: solo
            ? '오늘 한 운동을 하나씩 적어 두면 날짜별로 모여요.'
            : '수업에서 한 운동을 하나씩 적어 두면 날짜별로 모여요.',
      );
    }
    final days = groupByDate(member.workouts, (w) => w.date);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSize.page, 0, AppSize.page, 24),
      children: [
        for (final day in days)
          DayBlock(
            date: day.key,
            trailing: _summary(day.value),
            columns: true,
            children: [
              for (final record in day.value) ...[
                if (record != day.value.first) const Hairline(),
                SwipeToDelete(
                  key: ObjectKey(record),
                  onDelete: () => onDelete(record),
                  child: WorkoutLine(
                    record,
                    previous: member.previousOf(record),
                    fresh: identical(record, fresh),
                  ),
                ),
                const Hairline(),
              ],
            ],
          ),
        const Padding(
          padding: EdgeInsets.only(top: 20),
          child: Text('기록을 왼쪽으로 밀면 지워져요', style: AppText.sub),
        ),
      ],
    );
  }
}

class _MealList extends StatelessWidget {
  const _MealList({required this.member, required this.onDelete});

  final Member member;
  final ValueChanged<MealRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    if (member.meals.isEmpty) {
      return const EmptyNote(
        title: '아직 식단 기록이 없어요',
        body: '끼니를 적어 두면 날짜마다 네 줄에 담겨요.',
      );
    }
    final days = groupByDate(member.meals, (m) => m.date);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSize.page, 0, AppSize.page, 24),
      children: [
        for (final day in days)
          DayBlock(
            date: day.key,
            trailing: '${day.value.map((m) => m.type).toSet().length}끼',
            children: [MealRows(meals: day.value, onDelete: onDelete)],
          ),
      ],
    );
  }
}

class _LessonList extends StatelessWidget {
  const _LessonList({required this.member, required this.onDelete});

  final Member member;
  final ValueChanged<LessonNote> onDelete;

  @override
  Widget build(BuildContext context) {
    if (member.lessons.isEmpty) {
      return const EmptyNote(
        title: '아직 수업 기록이 없어요',
        body: '수업에서 한 내용을 적어 두면\n다음 수업 전에 바로 볼 수 있어요.',
      );
    }
    final days = groupByDate(member.lessons, (n) => n.date);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSize.page, 0, AppSize.page, 24),
      children: [
        for (final day in days)
          DayBlock(
            date: day.key,
            trailing: '${day.value.length}건',
            children: [
              for (final note in day.value) ...[
                LessonLine(note, onDelete: () => onDelete(note)),
                const Hairline(),
              ],
            ],
          ),
      ],
    );
  }
}
