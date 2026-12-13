import 'package:flutter/material.dart';

import '../models/lesson_note.dart';
import '../models/meal_record.dart';
import '../models/workout_record.dart';
import '../utils/date_utils.dart';
import '../theme/app_theme.dart';
import 'app_controls.dart';

/// 하루치 기록 묶음. 맨 위에 날짜 줄이 있고 그 아래에 기록([children])이 쌓인다.
/// 오늘이면 날짜 줄에 옅은 파랑이 깔린다.
/// [columns]를 켜면 날짜 줄 아래에 표의 머리(운동 | 무게 | 횟수 | 세트)를 적는다.
class DayBlock extends StatelessWidget {
  const DayBlock({
    super.key,
    required this.date,
    required this.trailing,
    required this.children,
    this.columns = false,
  });

  final DateTime date;

  /// 그날의 요약 (합계, 끼니 수, 일정 건수).
  final String trailing;
  final List<Widget> children;
  final bool columns;

  static Widget _head(String text, double width) => SizedBox(
    width: width,
    child: Text(text, textAlign: TextAlign.right, style: AppText.caption),
  );

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, today());
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: isToday ? AppColors.tint : AppColors.field,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Text(
                  relativeDay(date),
                  style: AppText.label.copyWith(
                    color: isToday ? AppColors.accentInk : AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(fullDay(date), style: AppText.sub)),
                Text(trailing, style: AppText.label),
              ],
            ),
          ),
          if (columns)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Row(
                  children: [
                    const Expanded(child: Text('운동', style: AppText.caption)),
                    _head('무게', AppSize.weightCol),
                    _head('횟수', AppSize.countCol),
                    _head('세트', AppSize.countCol),
                  ],
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// 운동 기록 한 줄. 표의 한 줄처럼 이름은 왼쪽, 무게·횟수·세트는 오른쪽에 줄 맞춘다.
/// 지난번 같은 운동보다 늘었으면 이름 아래에 파란 글자로 적는다.
/// [fresh]면 방금 저장한 기록이라 줄에 옅은 파랑이 깔렸다가 사라진다.
class WorkoutLine extends StatelessWidget {
  const WorkoutLine(
    this.record, {
    super.key,
    this.previous,
    this.fresh = false,
  });

  final WorkoutRecord record;
  final WorkoutRecord? previous;
  final bool fresh;

  static final _unit = AppText.sub.copyWith(fontWeight: FontWeight.w600);

  Widget _count(int n, String unit) => SizedBox(
    width: AppSize.countCol,
    child: Text.rich(
      TextSpan(
        style: AppText.figure,
        children: [
          TextSpan(text: '$n'),
          TextSpan(text: unit, style: _unit),
        ],
      ),
      textAlign: TextAlign.right,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final w = record;
    final weight = w.isBodyweight ? '맨몸' : '${w.weightLabel}kg';
    final before = previous;
    final change = before == null ? null : w.changeFrom(before);
    // 움직임 줄이기를 켠 기기에서는 색이 사라지는 움직임 없이 바로 보여 준다.
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: [
        '${w.name}, $weight, ${w.reps}회, ${w.sets}세트',
        if (change != null) '지난번보다 ${change.label}',
      ].join(', '),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: fresh && !still ? AppColors.tint : AppColors.ground,
            end: AppColors.ground,
          ),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeIn,
          builder: (context, color, child) =>
              ColoredBox(color: color ?? AppColors.ground, child: child),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.name, style: AppText.row),
                      if (change != null) _Change(change),
                    ],
                  ),
                ),
                SizedBox(
                  width: AppSize.weightCol,
                  child: w.isBodyweight
                      ? const Text(
                          '맨몸',
                          textAlign: TextAlign.right,
                          style: AppText.title,
                        )
                      : Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: w.weightLabel,
                                style: AppText.figureLead,
                              ),
                              TextSpan(text: 'kg', style: _unit),
                            ],
                          ),
                          textAlign: TextAlign.right,
                        ),
                ),
                _count(w.reps, '회'),
                _count(w.sets, '세트'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 지난번보다 늘거나 준 만큼. 는 것은 파랑, 준 것은 옅게 적는다.
class _Change extends StatelessWidget {
  const _Change(this.change);

  final WorkoutChange change;

  @override
  Widget build(BuildContext context) {
    final color = change.up ? AppColors.accentInk : AppColors.sub;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            change.up ? Icons.arrow_upward : Icons.arrow_downward,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            '지난번보다 ${change.label}',
            style: AppText.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// 최근 7일 가운데 기록한 날을 보여 준다. [days]는 엿새 전부터 오늘까지다.
/// [labels]를 켜면 요일과 날짜가 적힌 달력 칸 일곱 개로, 끄면 작은 네모 일곱 개로 그린다.
/// 기록한 날은 파랗게 채운다.
class WeekTicks extends StatelessWidget {
  const WeekTicks({super.key, required this.days, this.labels = false});

  final List<bool> days;
  final bool labels;

  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  Widget _cell(int i) {
    final date = daysAgo(days.length - 1 - i);
    final on = days[i];
    final isToday = i == days.length - 1;
    return Column(
      children: [
        Text(
          isToday ? '오늘' : _weekdays[date.weekday - 1],
          style: AppText.caption.copyWith(
            color: isToday ? AppColors.ink : AppColors.sub,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: AppSize.dayCell,
          height: AppSize.dayCell,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? AppColors.accent : AppColors.ground,
            borderRadius: BorderRadius.circular(AppSize.radius - 4),
            border: on ? null : Border.all(color: AppColors.edge),
          ),
          child: Text(
            '${date.day}',
            style: AppText.dayNumber.copyWith(
              color: on ? AppColors.onInk : AppColors.sub,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = days.where((d) => d).length;
    return Semantics(
      label: '최근 7일 가운데 $count일 기록',
      child: ExcludeSemantics(
        child: labels
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (var i = 0; i < days.length; i++) _cell(i)],
              )
            : Row(
                children: [
                  for (final on in days)
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(right: 4),
                      color: on ? AppColors.accent : AppColors.off,
                    ),
                ],
              ),
      ),
    );
  }
}

/// 왼쪽으로 밀면 지워지는 줄.
class SwipeToDelete extends StatelessWidget {
  const SwipeToDelete({super.key, required this.onDelete, required this.child});

  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: key!,
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: AppColors.danger,
        child: Text(
          '삭제',
          style: AppText.label.copyWith(color: AppColors.onInk),
        ),
      ),
      child: child,
    );
  }
}

/// 하루 식단. 끼니 이름이 앞에 오는 네 줄(아침, 점심, 저녁, 간식)로 적는다.
class MealRows extends StatelessWidget {
  const MealRows({super.key, required this.meals, required this.onDelete});

  final List<MealRecord> meals;
  final ValueChanged<MealRecord> onDelete;

  Widget _row(MealType type) {
    final items = meals.where((m) => m.type == type).toList();
    final filled = items.isNotEmpty;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 13),
              child: SizedBox(
                width: 48,
                child: Text(
                  type.label,
                  style: AppText.label.copyWith(
                    color: filled ? AppColors.ink : AppColors.sub,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!filled)
                    const Padding(
                      padding: EdgeInsets.only(top: 13),
                      child: Text('기록 없음', style: AppText.sub),
                    ),
                  for (final meal in items)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 11),
                            child: Text(meal.content, style: AppText.body),
                          ),
                        ),
                        IconButton(
                          tooltip: '${type.label} 기록 삭제',
                          onPressed: () => onDelete(meal),
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          iconSize: 18,
                          color: AppColors.sub,
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final type in MealType.values) ...[_row(type), const Hairline()],
      ],
    );
  }
}

/// 수업 기록 한 건. 적은 내용을 그대로 보여 주고 오른쪽 끝에서 지운다.
class LessonLine extends StatelessWidget {
  const LessonLine(this.note, {super.key, required this.onDelete});

  final LessonNote note;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(note.content, style: AppText.body),
            ),
          ),
          IconButton(
            tooltip: '수업 기록 삭제',
            onPressed: onDelete,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            iconSize: 18,
            color: AppColors.sub,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
