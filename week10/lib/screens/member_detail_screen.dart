import 'package:flutter/material.dart';

import '../models/meal_record.dart';
import '../models/member.dart';
import '../models/member_store.dart';
import '../models/workout_record.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/member_card.dart';
import '../widgets/record_group.dart';
import '../widgets/record_sheets.dart';

/// 회원 상세 (핵심 화면): 회원 한 명의 운동 기록과 식단을 탭으로 모아 본다.
/// 이 화면은 넘겨받은 [member]의 기록만 읽고 쓴다.
class MemberDetailScreen extends StatelessWidget {
  const MemberDetailScreen({
    super.key,
    required this.store,
    required this.member,
    this.initialTab = 0,
  });

  final MemberStore store;
  final Member member;

  /// 처음 열릴 탭 (0: 운동 기록, 1: 식단).
  final int initialTab;

  void _showUndo(BuildContext context, String message, VoidCallback onUndo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: '되돌리기', onPressed: onUndo),
        ),
      );
  }

  Future<void> _addWorkout(BuildContext context) async {
    final record = await WorkoutSheet.show(context);
    if (record != null) store.addWorkout(member, record);
  }

  Future<void> _addMeal(BuildContext context) async {
    final record = await MealSheet.show(context);
    if (record != null) store.addMeal(member, record);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(title: const Text('회원 상세')),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _MemberHeader(member: member),
                  const TabBar(
                    tabs: [
                      Tab(text: '운동 기록'),
                      Tab(text: '식단'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _WorkoutTab(
                          member: member,
                          onAdd: () => _addWorkout(context),
                          onDelete: (record) {
                            store.removeWorkout(member, record);
                            _showUndo(
                              context,
                              '${record.name} 기록을 삭제했습니다',
                              () => store.addWorkout(member, record),
                            );
                          },
                        ),
                        _MealTab(
                          member: member,
                          onAdd: () => _addMeal(context),
                          onDelete: (record) {
                            store.removeMeal(member, record);
                            _showUndo(
                              context,
                              '${record.type.label} 식단을 삭제했습니다',
                              () => store.addMeal(member, record),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 상단 요약: 이름, 목표, 총 운동 기록 수, 메모.
class _MemberHeader extends StatelessWidget {
  const _MemberHeader({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(kPagePadding, 4, kPagePadding, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MemberAvatar(member: member, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textSub,
                        ),
                        children: [
                          const TextSpan(text: '목표 '),
                          TextSpan(
                            text: member.goal.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                          const TextSpan(text: '  ·  운동 기록 '),
                          TextSpan(
                            text: '${member.workouts.length}건',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (member.memo.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              member.memo,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSub,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 탭 공통 틀: 맨 위에 기록 추가 버튼, 그 아래 날짜별 묶음 또는 빈 상태 안내.
class _TabBody extends StatelessWidget {
  const _TabBody({
    required this.addLabel,
    required this.onAdd,
    required this.groups,
    required this.empty,
  });

  final String addLabel;
  final VoidCallback onAdd;
  final List<Widget> groups;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    final addButton = OutlinedButton.icon(
      onPressed: onAdd,
      icon: const Icon(Icons.add, color: AppColors.accent),
      label: Text(addLabel, style: const TextStyle(color: AppColors.accent)),
    );

    if (groups.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(kPagePadding, 16, kPagePadding, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            addButton,
            Expanded(child: empty),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(kPagePadding, 16, kPagePadding, 32),
      children: [
        addButton,
        ...groups,
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: Text(
            '기록을 옆으로 밀면 삭제됩니다',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSub),
          ),
        ),
      ],
    );
  }
}

class _WorkoutTab extends StatelessWidget {
  const _WorkoutTab({
    required this.member,
    required this.onAdd,
    required this.onDelete,
  });

  final Member member;
  final VoidCallback onAdd;
  final ValueChanged<WorkoutRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    final groups = groupByDate(member.workouts, (w) => w.date);

    return _TabBody(
      addLabel: '운동 기록 추가',
      onAdd: onAdd,
      empty: const EmptyState(
        icon: Icons.fitness_center,
        title: '운동 기록이 없습니다',
        description: '수업이 끝나면 오늘 한 운동을 적어 두세요.',
      ),
      groups: [
        for (final group in groups)
          RecordGroup(
            date: group.key,
            rows: [
              for (final record in group.value)
                SwipeToDelete(
                  key: ObjectKey(record),
                  onDelete: () => onDelete(record),
                  child: _WorkoutRow(record: record),
                ),
            ],
          ),
      ],
    );
  }
}

/// 운동 한 줄: 이름 | 무게 | 횟수 | 세트. 숫자는 자릿수를 맞춰 오른쪽 정렬한다.
class _WorkoutRow extends StatelessWidget {
  const _WorkoutRow({required this.record});

  final WorkoutRecord record;

  @override
  Widget build(BuildContext context) {
    Widget cell(String value, String unit, double width) {
      return SizedBox(
        width: width,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              TextSpan(
                text: unit,
                style: const TextStyle(fontSize: 13, color: AppColors.textSub),
              ),
            ],
          ),
          textAlign: TextAlign.right,
          maxLines: 1,
          softWrap: false,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Expanded(
            child: Text(
              record.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          cell(record.weightLabel, 'kg', 70),
          cell('${record.reps}', '회', 52),
          cell('${record.sets}', '세트', 58),
        ],
      ),
    );
  }
}

class _MealTab extends StatelessWidget {
  const _MealTab({
    required this.member,
    required this.onAdd,
    required this.onDelete,
  });

  final Member member;
  final VoidCallback onAdd;
  final ValueChanged<MealRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    final groups = groupByDate(member.meals, (m) => m.date);

    return _TabBody(
      addLabel: '식단 추가',
      onAdd: onAdd,
      empty: const EmptyState(
        icon: Icons.restaurant_outlined,
        title: '식단 기록이 없습니다',
        description: '회원이 먹은 끼니를 날짜별로 적어 두세요.',
      ),
      groups: [
        for (final group in groups)
          RecordGroup(
            date: group.key,
            rows: [
              // 같은 날 안에서는 아침 → 점심 → 저녁 → 간식 순서로 보여 준다.
              for (final record in [
                ...group.value,
              ]..sort((a, b) => a.type.index.compareTo(b.type.index)))
                SwipeToDelete(
                  key: ObjectKey(record),
                  onDelete: () => onDelete(record),
                  child: _MealRow(record: record),
                ),
            ],
          ),
      ],
    );
  }
}

/// 식단 한 줄: 끼니 이름 | 내용.
class _MealRow extends StatelessWidget {
  const _MealRow({required this.record});

  final MealRecord record;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Text(
              record.type.label,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
          ),
          Expanded(
            child: Text(
              record.content,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
