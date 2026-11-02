import 'package:flutter/foundation.dart';

import '../utils/date_utils.dart';
import 'meal_record.dart';
import 'member.dart';
import 'workout_record.dart';

/// 앱의 모든 데이터를 메모리(List)에 담아 두는 저장소.
/// 내용이 바뀌면 notifyListeners()로 화면에 알린다.
/// 앱을 새로 고치면 데이터는 사라진다.
class MemberStore extends ChangeNotifier {
  final List<Member> _members = [];
  int _nextId = 1;

  List<Member> get members => List.unmodifiable(_members);

  /// 오늘 운동이나 식단을 하나라도 기록한 회원 수.
  int get recordedTodayCount {
    final now = today();
    return _members.where((m) => m.hasRecordOn(now)).length;
  }

  Member addMember({
    required String name,
    required Goal goal,
    String memo = '',
  }) {
    final member = Member(id: _nextId++, name: name, goal: goal, memo: memo);
    _members.add(member);
    notifyListeners();
    return member;
  }

  void addWorkout(Member member, WorkoutRecord record) {
    member.workouts.add(record);
    notifyListeners();
  }

  void removeWorkout(Member member, WorkoutRecord record) {
    member.workouts.remove(record);
    notifyListeners();
  }

  void addMeal(Member member, MealRecord record) {
    member.meals.add(record);
    notifyListeners();
  }

  void removeMeal(Member member, MealRecord record) {
    member.meals.remove(record);
    notifyListeners();
  }
}
