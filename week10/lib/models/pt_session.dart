import 'member.dart';

/// PT 수업 일정 하나: 누구와, 언제, 무엇을 할지.
class PtSession {
  PtSession({required this.member, required this.start, this.memo = ''});

  final Member member;

  /// 수업 시작 날짜와 시각.
  final DateTime start;
  final String memo;

  /// 수업을 마쳤는지.
  bool done = false;

  /// 완료하면서 회원의 남은 PT 횟수를 하나 줄였는지 (완료를 취소할 때 되돌리려고).
  bool counted = false;
}
