// 개발용 미리보기 진입점. 화면 캡처와 디자인 비교에만 쓴다.
// 빌드: flutter build web -t lib/preview.dart
// 주소: /?screen=home&seed=normal  (screen: start|home|add|detail, seed: none|normal|stress)
import 'package:flutter/material.dart';

import 'models/meal_record.dart';
import 'models/member.dart';
import 'models/member_store.dart';
import 'models/workout_record.dart';
import 'preview/direction_a.dart';
import 'preview/direction_b.dart';
import 'preview/direction_c.dart';
import 'screens/add_member_screen.dart';
import 'screens/member_detail_screen.dart';
import 'screens/start_screen.dart';
import 'screens/trainer_home_screen.dart';
import 'theme/app_theme.dart';
import 'utils/date_utils.dart';
import 'widgets/phone_frame.dart';
import 'widgets/record_sheets.dart';

DateTime _daysAgo(int n) {
  final t = today();
  return DateTime(t.year, t.month, t.day - n);
}

/// 캡처용 예시 데이터. 실제 앱(main.dart)은 빈 상태로 시작한다.
MemberStore buildSeed(String seed) {
  final store = MemberStore();
  if (seed == 'none') return store;

  void w(Member m, int ago, String name, double kg, int reps, int sets) =>
      store.addWorkout(
        m,
        WorkoutRecord(
          date: _daysAgo(ago),
          name: name,
          weightKg: kg,
          reps: reps,
          sets: sets,
        ),
      );
  void meal(Member m, int ago, MealType type, String content) => store.addMeal(
    m,
    MealRecord(date: _daysAgo(ago), type: type, content: content),
  );

  final a = store.addMember(
    name: seed == 'stress' ? '남궁민수알렉산더크리스토퍼제임스주니어' : '박지수',
    goal: Goal.gain,
    memo: '왼쪽 무릎 수술 이력. 스쿼트는 가볍게, 런지는 통증 없을 때만.',
  );
  w(a, 0, '스쿼트', 60, 10, 4);
  w(a, 0, '레그 프레스', 122.5, 12, 4);
  w(a, 0, '루마니안 데드리프트', 50, 12, 3);
  w(a, 0, '레그 컬', 27.5, 15, 3);
  if (seed == 'stress') {
    w(a, 0, '레그 익스텐션', 35, 15, 3);
    w(a, 0, '힙 쓰러스트', 80, 10, 4);
    w(a, 0, '불가리안 스플릿 스쿼트', 12, 10, 3);
    w(a, 0, '카프 레이즈', 40, 20, 3);
    w(a, 0, '케이블 풀 스루', 25, 15, 3);
    w(a, 0, '행잉 레그 레이즈', 0, 12, 3);
    w(a, 0, '플랭크', 0, 1, 3);
    w(a, 0, '인클라인 덤벨 프레스 (양손 합산 기준으로 기록)', 32, 10, 3);
  }
  w(a, 2, '벤치프레스', 40, 10, 4);
  w(a, 2, '랫 풀다운', 35, 12, 4);
  w(a, 2, '시티드 로우', 30, 12, 3);
  w(a, 5, '스쿼트', 57.5, 10, 4);
  w(a, 5, '레그 프레스', 120, 12, 3);
  meal(a, 0, MealType.breakfast, '오트밀, 바나나 1개, 삶은 달걀 2개');
  meal(a, 0, MealType.lunch, '닭가슴살 150g, 현미밥 한 공기, 김치');
  meal(a, 0, MealType.snack, '프로틴 쉐이크, 아몬드 한 줌');
  meal(a, 1, MealType.breakfast, '그릭 요거트, 블루베리');
  meal(a, 1, MealType.lunch, '회사 구내식당 (제육볶음, 밥 반 공기)');
  meal(a, 1, MealType.dinner, '연어 샐러드, 고구마 1개');

  final b = store.addMember(name: '이도윤', goal: Goal.lose);
  w(b, 1, '트레드밀 인터벌', 0, 8, 1);
  final c = store.addMember(
    name: '최서연',
    goal: Goal.stamina,
    memo: '주 2회, 화·목 저녁',
  );
  w(c, 0, '케틀벨 스윙', 12, 15, 4);
  store.addMember(name: '정하준', goal: Goal.maintain);
  final e = store.addMember(name: '김나은', goal: Goal.lose);
  w(e, 9, '덤벨 숄더 프레스', 7, 12, 3);

  if (seed == 'stress') {
    const names = [
      '강민준',
      '윤서아',
      '임지호',
      '한예린',
      '오시우',
      '서하윤',
      '신도현',
      '권수아',
      '황건우',
      '안지유',
      '송은우',
      '류채원',
      '전서준',
      '홍다은',
      '고연우',
      '문소율',
      '양준서',
      '손지아',
      '배현우',
      '조아린',
      '백선우',
      '허윤서',
      '남이준',
      '심가은',
      '노태윤',
    ];
    for (final (i, n) in names.indexed) {
      final m = store.addMember(name: n, goal: Goal.values[i % 4]);
      if (i % 3 != 0) w(m, i % 11, '스쿼트', 40.0 + i, 10, 3);
    }
  }
  return store;
}

void main() {
  final q = Uri.base.queryParameters;
  final store = buildSeed(q['seed'] ?? 'normal');
  final Widget home = switch (q['screen'] ?? 'home') {
    'start' => StartScreen(store: store),
    'add' => AddMemberScreen(store: store),
    'dir' => switch (q['d']) {
      'b' => DirectionB(
        member: store.members.first,
        initialTab: q['tab'] == 'meal' ? 1 : 0,
      ),
      'c' => DirectionC(
        member: store.members.first,
        initialTab: q['tab'] == 'meal' ? 1 : 0,
      ),
      _ => DirectionA(
        member: store.members.first,
        initialTab: q['tab'] == 'meal' ? 1 : 0,
      ),
    },
    'detail' => _AutoOpen(
      sheet: q['sheet'],
      child: MemberDetailScreen(
        store: store,
        initialTab: q['tab'] == 'meal' ? 1 : 0,
        member: store.members.isEmpty
            ? store.addMember(name: '박지수', goal: Goal.gain)
            : store.members.first,
      ),
    ),
    _ => TrainerHomeScreen(store: store, trainerName: '김민수'),
  };
  runApp(
    MaterialApp(
      title: 'PT노트 미리보기',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) => PhoneFrame(child: child!),
      home: home,
    ),
  );
}

/// 캡처용: 화면이 뜨자마자 바텀시트를 열어 둔다.
class _AutoOpen extends StatefulWidget {
  const _AutoOpen({required this.sheet, required this.child});

  final String? sheet;
  final Widget child;

  @override
  State<_AutoOpen> createState() => _AutoOpenState();
}

class _AutoOpenState extends State<_AutoOpen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.sheet == 'workout') WorkoutSheet.show(context);
      if (widget.sheet == 'meal') MealSheet.show(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
