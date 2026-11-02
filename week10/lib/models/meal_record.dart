/// 끼니 종류. 선언 순서가 화면에 보이는 순서다.
enum MealType {
  breakfast('아침'),
  lunch('점심'),
  dinner('저녁'),
  snack('간식');

  const MealType(this.label);

  final String label;
}

/// 식단 기록 한 줄: 날짜, 끼니, 먹은 내용.
class MealRecord {
  MealRecord({required this.date, required this.type, required this.content});

  final DateTime date;
  final MealType type;
  final String content;
}
