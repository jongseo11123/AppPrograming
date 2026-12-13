import 'package:flutter/foundation.dart';

import '../utils/date_utils.dart';
import 'lesson_note.dart';
import 'meal_record.dart';
import 'member.dart';
import 'pt_session.dart';
import 'workout_record.dart';

/// 앱의 모든 데이터를 메모리(List)에 담아 두는 저장소.
/// 내용이 바뀌면 notifyListeners()로 화면에 알린다.
/// 앱을 새로 고치면 데이터는 사라진다.
class MemberStore extends ChangeNotifier {
  final List<Member> _members = [];
  Member? _me;
  final List<PtSession> _sessions = [];
  int _nextId = 1;

  /// 트레이너가 등록한 회원들.
  List<Member> get members => List.unmodifiable(_members);

  /// 개인회원으로 시작한 사람 본인. 아직 시작하지 않았으면 null.
  Member? get me => _me;

  /// 오늘 운동이나 식단을 하나라도 기록한 회원 수.
  int get recordedTodayCount {
    final now = today();
    return _members.where((m) => m.hasRecordOn(now)).length;
  }

  Member addMember({
    required String name,
    required String goal,
    int tone = 0,
    String memo = '',
    int? ptLeft,
    String condition = '',
  }) {
    final member = Member(
      id: _nextId++,
      name: name,
      goal: goal,
      tone: tone,
      memo: memo,
      ptLeft: ptLeft,
      condition: condition,
    );
    _members.add(member);
    notifyListeners();
    return member;
  }

  /// 개인회원 본인 정보를 만든다. 트레이너의 회원 목록에는 들어가지 않는다.
  Member setMe({
    required String name,
    required String goal,
    int tone = 0,
    String gym = '',
    String trainerName = '',
  }) {
    final me = Member(
      id: _nextId++,
      name: name,
      goal: goal,
      tone: tone,
      gym: gym,
      trainerName: trainerName,
    );
    _me = me;
    notifyListeners();
    return me;
  }

  /// 회원을 지운다. 그 회원의 운동·식단 기록과 PT 일정도 함께 사라진다.
  void removeMember(Member member) {
    _members.remove(member);
    _sessions.removeWhere((s) => s.member == member);
    notifyListeners();
  }

  /// 회원 정보를 고친다. 기록과 일정은 그대로 둔다.
  void updateMember(
    Member member, {
    required String name,
    required String goal,
    required int tone,
    String memo = '',
    int? ptLeft,
    String condition = '',
    String gym = '',
    String trainerName = '',
  }) {
    member
      ..name = name
      ..goal = goal
      ..tone = tone
      ..memo = memo
      ..ptLeft = ptLeft
      ..condition = condition
      ..gym = gym
      ..trainerName = trainerName;
    notifyListeners();
  }

  /// 수업 완료를 켜고 끈다. 남은 PT 횟수를 적어 둔 회원이면 하나 줄이고,
  /// 완료를 취소하면 줄였던 만큼 되돌린다.
  void toggleSessionDone(PtSession session) {
    final member = session.member;
    if (!session.done) {
      session.done = true;
      final left = member.ptLeft;
      if (left != null && left > 0) {
        member.ptLeft = left - 1;
        session.counted = true;
      }
    } else {
      session.done = false;
      if (session.counted) {
        member.ptLeft = (member.ptLeft ?? 0) + 1;
        session.counted = false;
      }
    }
    notifyListeners();
  }

  /// 모든 PT 일정. 빠른 시각이 먼저 온다.
  List<PtSession> get sessions =>
      [..._sessions]..sort((a, b) => a.start.compareTo(b.start));

  /// 이 회원의 아직 지나지 않은 가장 가까운 수업. 없으면 null.
  PtSession? nextSessionFor(Member member) {
    final now = DateTime.now();
    for (final s in sessions) {
      if (s.member == member && s.start.isAfter(now)) return s;
    }
    return null;
  }

  void addSession(PtSession session) {
    _sessions.add(session);
    notifyListeners();
  }

  void removeSession(PtSession session) {
    _sessions.remove(session);
    notifyListeners();
  }

  /// [at]을 주면 그 자리에 넣는다 (삭제를 되돌릴 때 원래 자리로).
  void addWorkout(Member member, WorkoutRecord record, {int? at}) {
    final list = member.workouts;
    list.insert((at ?? list.length).clamp(0, list.length), record);
    notifyListeners();
  }

  /// 지운 기록이 있던 자리를 돌려준다.
  int removeWorkout(Member member, WorkoutRecord record) {
    final index = member.workouts.indexOf(record);
    if (index >= 0) member.workouts.removeAt(index);
    notifyListeners();
    return index < 0 ? member.workouts.length : index;
  }

  void addMeal(Member member, MealRecord record, {int? at}) {
    final list = member.meals;
    list.insert((at ?? list.length).clamp(0, list.length), record);
    notifyListeners();
  }

  int removeMeal(Member member, MealRecord record) {
    final index = member.meals.indexOf(record);
    if (index >= 0) member.meals.removeAt(index);
    notifyListeners();
    return index < 0 ? member.meals.length : index;
  }

  void addLesson(Member member, LessonNote note, {int? at}) {
    final list = member.lessons;
    list.insert((at ?? list.length).clamp(0, list.length), note);
    notifyListeners();
  }

  int removeLesson(Member member, LessonNote note) {
    final index = member.lessons.indexOf(note);
    if (index >= 0) member.lessons.removeAt(index);
    notifyListeners();
    return index < 0 ? member.lessons.length : index;
  }
}
