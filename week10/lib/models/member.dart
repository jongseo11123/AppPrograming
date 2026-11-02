import '../utils/date_utils.dart';
import 'meal_record.dart';
import 'workout_record.dart';

/// 회원의 운동 목표.
enum Goal {
  lose('감량'),
  gain('증량'),
  maintain('유지'),
  stamina('체력');

  const Goal(this.label);

  final String label;
}

/// 회원 한 명. 운동 기록과 식단은 회원마다 따로 가지고 있어서
/// 다른 회원의 기록과 섞이지 않는다.
class Member {
  Member({
    required this.id,
    required this.name,
    required this.goal,
    this.memo = '',
  });

  final int id;
  final String name;
  final Goal goal;
  final String memo;

  final List<WorkoutRecord> workouts = [];
  final List<MealRecord> meals = [];

  /// 아바타에 쓰는 이름 첫 글자.
  String get initial => name.isEmpty ? '?' : name.substring(0, 1);

  /// 가장 최근 운동 날짜. 기록이 없으면 null.
  DateTime? get lastWorkoutDate {
    if (workouts.isEmpty) return null;
    return workouts.map((w) => w.date).reduce((a, b) => a.isAfter(b) ? a : b);
  }

  /// 해당 날짜에 운동이나 식단 기록이 하나라도 있는지.
  bool hasRecordOn(DateTime day) {
    return workouts.any((w) => isSameDay(w.date, day)) ||
        meals.any((m) => isSameDay(m.date, day));
  }
}
