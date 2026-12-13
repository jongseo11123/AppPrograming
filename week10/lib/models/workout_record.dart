/// 운동 기록 한 줄: 운동 이름, 무게(kg), 횟수, 세트.
class WorkoutRecord {
  WorkoutRecord({
    required this.date,
    required this.name,
    required this.weightKg,
    required this.reps,
    required this.sets,
  });

  final DateTime date;
  final String name;

  /// 0이면 맨몸 운동.
  final double weightKg;
  final int reps;
  final int sets;

  bool get isBodyweight => weightKg <= 0;

  /// 무게 × 횟수 × 세트.
  double get volume => weightKg * reps * sets;

  /// 60.0 → "60", 42.5 → "42.5"
  String get weightLabel => _trim(weightKg);

  /// 지난번 같은 운동([before])과 견준 차이. 차이가 없으면 null.
  /// 무게가 달라졌으면 무게로("+5kg"), 무게가 같으면 총 횟수로("+6회") 견준다.
  WorkoutChange? changeFrom(WorkoutRecord before) {
    final kg = weightKg - before.weightKg;
    if (kg != 0) {
      return WorkoutChange('${kg > 0 ? '+' : '-'}${_trim(kg.abs())}kg', kg > 0);
    }
    final count = reps * sets - before.reps * before.sets;
    if (count == 0) return null;
    return WorkoutChange('${count > 0 ? '+' : '-'}${count.abs()}회', count > 0);
  }

  static String _trim(double n) =>
      n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toString();
}

/// 지난 기록과의 차이. [up]이면 늘었다.
class WorkoutChange {
  const WorkoutChange(this.label, this.up);

  final String label;
  final bool up;
}
