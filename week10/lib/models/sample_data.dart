import '../utils/date_utils.dart';
import 'lesson_note.dart';
import 'meal_record.dart';
import 'member.dart';
import 'member_store.dart';
import 'pt_session.dart';
import 'workout_record.dart';

/// 앱을 켰을 때 바로 둘러볼 수 있게 넣어 두는 예시 데이터:
/// 회원 다섯 명과 그 회원들의 운동 기록, 식단, PT 일정.
/// 원래는 회원과 트레이너가 직접 적어야 쌓이는 내용이다.
/// 날짜는 오늘을 기준으로 만들어서, 언제 켜도 "오늘", "어제" 기록이 보인다.
MemberStore buildSampleStore() {
  final store = MemberStore();

  void w(Member m, int ago, String name, double kg, int reps, int sets) =>
      store.addWorkout(
        m,
        WorkoutRecord(
          date: daysAgo(ago),
          name: name,
          weightKg: kg,
          reps: reps,
          sets: sets,
        ),
      );
  void meal(Member m, int ago, MealType type, String content) => store.addMeal(
    m,
    MealRecord(date: daysAgo(ago), type: type, content: content),
  );

  void lesson(Member m, int ago, String content) =>
      store.addLesson(m, LessonNote(date: daysAgo(ago), content: content));

  final minsu = store.addMember(
    name: '김민수',
    goal: '체중 감량',
    tone: 0,
    memo: '왼쪽 무릎 수술 이력. 스쿼트는 가볍게.',
    ptLeft: 12,
    condition: '체중 78kg, 무릎 통증 없음',
  );
  final seoyeon = store.addMember(
    name: '이서연',
    goal: '근력 증가',
    tone: 1,
    ptLeft: 3,
  );
  final jihun = store.addMember(name: '박지훈', goal: '체력 향상', tone: 2);
  final yuna = store.addMember(name: '최유나', goal: '자세 교정', tone: 3);
  store.addMember(name: '정하준', goal: '근력 증가', tone: 4);

  w(minsu, 0, '스쿼트', 60, 10, 3);
  w(minsu, 0, '레그 프레스', 100, 12, 3);
  w(minsu, 0, '랫풀다운', 35, 12, 3);
  w(minsu, 0, '푸시업', 0, 15, 3);
  w(minsu, 2, '벤치프레스', 40, 10, 3);
  w(minsu, 2, '덤벨 로우', 14, 12, 3);
  w(minsu, 5, '데드리프트', 70, 8, 3);
  w(minsu, 5, '스쿼트', 55, 10, 3);
  w(minsu, 5, '랫풀다운', 35, 10, 3);
  meal(minsu, 0, MealType.breakfast, '현미밥 반 공기, 계란 2개, 김치');
  meal(minsu, 0, MealType.lunch, '닭가슴살 샐러드, 고구마 1개');
  meal(minsu, 0, MealType.snack, '그릭요거트, 아몬드 한 줌');
  meal(minsu, 1, MealType.breakfast, '오트밀, 바나나 1개');
  meal(minsu, 1, MealType.lunch, '제육덮밥 (밥은 절반만)');
  meal(minsu, 1, MealType.dinner, '연어 구이, 두부, 시금치나물');

  lesson(minsu, 2, '상체. 벤치프레스 자세 잡음.\n팔꿈치가 벌어져서 다음에 다시 확인.');
  lesson(minsu, 5, '하체. 스쿼트 깊이 좋아짐. 무릎 통증 없음.\n다음 수업에 5kg 올리기로 함.');

  w(seoyeon, 0, '데드리프트', 50, 8, 4);
  w(seoyeon, 0, '힙 쓰러스트', 60, 12, 3);
  w(seoyeon, 3, '데드리프트', 45, 8, 4);
  w(seoyeon, 3, '힙 쓰러스트', 60, 12, 3);
  meal(seoyeon, 0, MealType.lunch, '소고기 미역국, 잡곡밥');
  lesson(seoyeon, 3, '데드리프트 허리 말림 교정. 힙 쓰러스트는 무게 유지.');

  w(jihun, 1, '케틀벨 스윙', 12, 15, 4);
  w(jihun, 1, '버피', 0, 10, 3);

  w(yuna, 4, '시티드 로우', 20, 12, 3);
  w(yuna, 4, '페이스 풀', 12.5, 15, 3);

  void pt(Member m, int daysAhead, int hour, int minute, [String memo = '']) {
    final d = daysAgo(-daysAhead);
    store.addSession(
      PtSession(
        member: m,
        start: DateTime(d.year, d.month, d.day, hour, minute),
        memo: memo,
      ),
    );
  }

  pt(minsu, 0, 10, 0, '하체. 무릎 상태 먼저 확인');
  pt(seoyeon, 0, 19, 30, '데드리프트 자세');
  pt(jihun, 1, 7, 0);
  pt(yuna, 1, 18, 0, '어깨 가동성');
  pt(minsu, 3, 10, 0);

  return store;
}
