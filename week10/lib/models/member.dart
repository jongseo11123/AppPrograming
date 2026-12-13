import '../utils/date_utils.dart';
import 'lesson_note.dart';
import 'meal_record.dart';
import 'workout_record.dart';

/// 목표로 바로 고를 수 있는 보기. 이 밖의 목표는 직접 적는다.
const goalPresets = ['체중 감량', '근력 증가', '체력 향상', '자세 교정'];

/// 회원 한 명. 운동 기록과 식단은 회원마다 따로 가지고 있어서
/// 다른 회원의 기록과 섞이지 않는다.
/// 혼자 쓰는 개인회원도 같은 모양으로 담는다.
class Member {
  Member({
    required this.id,
    required this.name,
    required this.goal,
    this.tone = 0,
    this.memo = '',
    this.gym = '',
    this.trainerName = '',
    this.ptLeft,
    this.condition = '',
  });

  final int id;

  // 아래 값들은 회원 정보 수정에서 바뀔 수 있다 (MemberStore.updateMember).
  String name;
  String goal;

  /// 이 회원의 색 번호 (AppColors.tones 순서).
  int tone;
  String memo;

  /// 남은 PT 횟수. 적지 않았으면 null. 일정에서 수업을 완료하면 하나 줄어든다.
  int? ptLeft;

  /// 몸 상태 (체중, 아픈 곳 등). 안 적었으면 빈 글자.
  String condition;

  /// 개인회원이 적은 다니는 헬스장과 담당 트레이너. 안 적었으면 빈 글자.
  String gym;
  String trainerName;

  final List<WorkoutRecord> workouts = [];
  final List<MealRecord> meals = [];

  /// 트레이너가 적은 수업 기록 (그날 수업에서 한 내용).
  final List<LessonNote> lessons = [];

  /// [record]보다 앞선 날에 한 같은 이름의 운동 가운데 가장 최근 것. 없으면 null.
  WorkoutRecord? previousOf(WorkoutRecord record) {
    final day = dateOnly(record.date);
    WorkoutRecord? found;
    for (final w in workouts) {
      if (w.name != record.name || !dateOnly(w.date).isBefore(day)) continue;
      if (found == null || w.date.isAfter(found.date)) found = w;
    }
    return found;
  }

  /// 운동이든 식단이든 마지막으로 기록한 날. 기록이 없으면 null.
  DateTime? get lastRecordDate {
    DateTime? last;
    for (final d in [
      ...workouts.map((w) => w.date),
      ...meals.map((m) => m.date),
    ]) {
      if (last == null || d.isAfter(last)) last = d;
    }
    return last;
  }

  /// 가장 최근에 운동한 날의 한 줄 요약: "2일 전: 벤치프레스 외 1개".
  /// 수업 전에 지난번에 뭘 했는지 바로 보려고 쓴다. 기록이 없으면 null.
  String? get lastWorkoutSummary {
    if (workouts.isEmpty) return null;
    final last = workouts
        .map((w) => dateOnly(w.date))
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final thatDay = workouts.where((w) => isSameDay(w.date, last)).toList();
    final rest = thatDay.length - 1;
    return '${relativeDay(last)}: ${thatDay.first.name}'
        '${rest > 0 ? ' 외 $rest개' : ''}';
  }

  int workoutCountOn(DateTime day) =>
      workouts.where((w) => isSameDay(w.date, day)).length;

  int mealCountOn(DateTime day) =>
      meals.where((m) => isSameDay(m.date, day)).length;

  /// 해당 날짜에 운동이나 식단 기록이 하나라도 있는지.
  bool hasRecordOn(DateTime day) => workoutCountOn(day) + mealCountOn(day) > 0;
}
