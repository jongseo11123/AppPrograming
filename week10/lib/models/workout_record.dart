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
  final double weightKg;
  final int reps;
  final int sets;

  /// 60.0 → "60", 42.5 → "42.5"
  String get weightLabel {
    final isWhole = weightKg == weightKg.roundToDouble();
    return isWhole ? weightKg.toStringAsFixed(0) : weightKg.toString();
  }
}
