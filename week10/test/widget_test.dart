// 핵심 기능을 화면을 직접 눌러 확인하는 위젯 테스트.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week10/main.dart';
import 'package:week10/models/member_store.dart';

/// 폰 크기 화면에서 앱을 연다.
Future<void> openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // 테스트는 예시 데이터 없이 빈 상태에서 시작한다.
  await tester.pumpWidget(FitieumApp(store: MemberStore()));
}

/// 트레이너로 들어가 회원 탭을 연다.
Future<void> enterTrainerHome(WidgetTester tester) async {
  await openApp(tester);
  await tester.tap(find.text('트레이너로 시작'));
  await tester.pumpAndSettle();
  // 트레이너 화면은 홈 탭에서 시작한다. 회원 탭으로 옮긴다.
  await tester.tap(find.text('회원'));
  await tester.pumpAndSettle();
}

Future<void> addMember(WidgetTester tester, String name, String goal) async {
  await tester.tap(find.text('회원 추가'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('member-name')), name);
  await tester.ensureVisible(find.text(goal));
  await tester.tap(find.text(goal));
  await tester.tap(find.text('회원 저장'));
  await tester.pumpAndSettle();
}

Future<void> addWorkout(
  WidgetTester tester,
  String name, {
  String kg = '60',
}) async {
  await tester.tap(find.text('운동 기록 추가'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('workout-name')), name);
  await tester.enterText(find.byKey(const Key('workout-kg')), kg);
  await tester.tap(find.text('운동 기록 저장'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('시작 화면에 트레이너와 개인회원 두 가지가 있다', (tester) async {
    await openApp(tester);
    expect(find.text('핏이음', findRichText: true), findsOneWidget);
    expect(find.text('트레이너로 시작'), findsOneWidget);
    expect(find.text('개인회원으로 시작'), findsOneWidget);
  });

  testWidgets('빈 상태 안내가 보이고, 저장하면 회원 타일이 생긴다', (tester) async {
    await enterTrainerHome(tester);
    expect(find.text('아직 회원이 없어요'), findsOneWidget);

    await addMember(tester, '박지수', '근력 증가');
    expect(find.text('아직 회원이 없어요'), findsNothing);
    expect(find.text('박지수'), findsOneWidget);
    expect(find.text('근력 증가'), findsOneWidget);
    expect(find.text('1명'), findsOneWidget);
  });

  testWidgets('이름이나 목표를 비우고 저장하면 오류가 뜨고 저장되지 않는다', (tester) async {
    await enterTrainerHome(tester);
    await tester.tap(find.text('회원 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('회원 저장'));
    await tester.pumpAndSettle();
    expect(find.text('이름을 적어 주세요'), findsOneWidget);
    expect(find.text('하나를 고르거나 직접 적어 주세요'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('아직 회원이 없어요'), findsOneWidget);
  });

  testWidgets('이름으로 회원을 찾는다', (tester) async {
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '체중 감량');
    await addMember(tester, '나은', '체력 향상');

    await tester.enterText(find.byKey(const Key('member-search')), '나');
    await tester.pumpAndSettle();
    expect(find.text('가영'), findsNothing);
    expect(find.text('나은'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('member-search')), '없는이름');
    await tester.pumpAndSettle();
    expect(find.text('"없는이름" 회원을 못 찾았어요'), findsOneWidget);
  });

  testWidgets('회원 A의 운동 기록은 회원 A 상세에만 보이고, 밀어서 지우고 되돌린다', (tester) async {
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '체중 감량');
    await addMember(tester, '나은', '체력 향상');

    // 회원 A(가영)에 운동 기록 추가
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();
    expect(find.text('아직 운동 기록이 없어요'), findsOneWidget);

    // 운동 이름이 비어 있으면 오류
    await tester.tap(find.text('운동 기록 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('운동 기록 저장'));
    await tester.pumpAndSettle();
    expect(find.text('운동 이름을 적어 주세요'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('workout-name')), '스쿼트');
    await tester.enterText(find.byKey(const Key('workout-kg')), '60');
    await tester.tap(find.text('운동 기록 저장'));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsOneWidget);
    // 60kg × 10회 × 3세트
    expect(find.text('합계 1,800kg'), findsOneWidget);

    // 홈 타일에 오늘 기록이 표시된다
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('오늘 운동 1'), findsOneWidget);
    expect(find.text('2명, 오늘 기록 1명'), findsOneWidget);

    // 회원 B(나은)에는 보이지 않는다
    await tester.tap(find.text('나은'));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsNothing);
    expect(find.text('아직 운동 기록이 없어요'), findsOneWidget);

    // 다시 회원 A로 돌아가면 그대로 있고, 밀어서 지운 뒤 되돌릴 수 있다
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsOneWidget);
    await tester.drag(find.text('스쿼트'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsNothing);
    expect(find.text('아직 운동 기록이 없어요'), findsOneWidget);

    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsOneWidget);
  });

  testWidgets('식단은 고른 끼니 칸에 담기고, 지울 수 있다', (tester) async {
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '체중 감량');
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('식단'));
    await tester.pumpAndSettle();
    expect(find.text('아직 식단 기록이 없어요'), findsOneWidget);

    await tester.tap(find.text('식단 기록 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('점심'));
    await tester.enterText(find.byKey(const Key('meal-content')), '닭가슴살 샐러드');
    await tester.tap(find.text('식단 기록 저장'));
    await tester.pumpAndSettle();
    expect(find.text('닭가슴살 샐러드'), findsOneWidget);
    expect(find.text('1끼'), findsOneWidget);

    await tester.tap(find.byTooltip('점심 기록 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('닭가슴살 샐러드'), findsNothing);
    expect(find.text('아직 식단 기록이 없어요'), findsOneWidget);
  });

  testWidgets('수업 기록은 적은 회원의 수업 탭에만 날짜별로 쌓이고, 지울 수 있다', (tester) async {
    // 준비: 회원 두 명을 만들고 가영의 수업 탭을 연다.
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '체중 감량');
    await addMember(tester, '나은', '근력 증가');
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('수업'));
    await tester.pumpAndSettle();
    expect(find.text('아직 수업 기록이 없어요'), findsOneWidget);

    // 실행: 내용을 비우고 저장해 본 뒤, 내용을 적어 저장한다.
    await tester.tap(find.text('수업 기록 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('수업 기록 저장'));
    await tester.pumpAndSettle();
    expect(find.text('수업 내용을 적어 주세요'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('lesson-content')),
      '하체. 스쿼트 자세 교정',
    );
    await tester.tap(find.text('수업 기록 저장'));
    await tester.pumpAndSettle();

    // 확인: 오늘 날짜 아래에 한 건으로 보인다.
    expect(find.text('하체. 스쿼트 자세 교정'), findsOneWidget);
    expect(find.text('오늘'), findsNWidgets(2)); // 달력 칸과 날짜 띠
    expect(find.text('1건'), findsOneWidget);

    // 확인: 다른 회원의 수업 탭에는 보이지 않는다.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('나은'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('수업'));
    await tester.pumpAndSettle();
    expect(find.text('하체. 스쿼트 자세 교정'), findsNothing);
    expect(find.text('아직 수업 기록이 없어요'), findsOneWidget);

    // 확인: 지우면 빈 상태로 돌아간다.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('수업'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('수업 기록 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('하체. 스쿼트 자세 교정'), findsNothing);
    expect(find.text('아직 수업 기록이 없어요'), findsOneWidget);
  });

  testWidgets('일정 탭에서 회원의 PT 일정을 잡고 지운다', (tester) async {
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '체중 감량');
    await addMember(tester, '나은', '체력 향상');

    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();
    expect(find.text('잡힌 일정이 없어요'), findsOneWidget);

    // 회원을 고르지 않으면 오류
    await tester.tap(find.text('일정 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('일정 저장'));
    await tester.pumpAndSettle();
    expect(find.text('회원을 골라 주세요'), findsOneWidget);

    await tester.tap(find.byTooltip('하루 뒤'));
    await tester.tap(find.text('나은'));
    await tester.enterText(find.byKey(const Key('session-memo')), '하체');
    await tester.tap(find.text('일정 저장'));
    await tester.pumpAndSettle();
    expect(find.text('나은'), findsOneWidget);
    expect(find.text('하체'), findsOneWidget);
    expect(find.text('내일'), findsOneWidget);
    expect(find.text('오늘 수업 0건'), findsOneWidget);

    // 일정을 누르면 그 회원의 상세로 가고, 다음 수업이 보인다
    await tester.tap(find.text('나은'));
    await tester.pumpAndSettle();
    expect(find.textContaining('다음 수업 내일'), findsOneWidget);
    await addWorkout(tester, '스쿼트');
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // 일정 타일에서 지난번에 한 운동이 바로 보인다
    expect(find.text('지난 운동 오늘: 스쿼트'), findsOneWidget);

    await tester.drag(find.text('하체'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('잡힌 일정이 없어요'), findsOneWidget);
    await tester.tap(find.text('되돌리기'));
    await tester.pumpAndSettle();
    expect(find.text('하체'), findsOneWidget);
  });

  testWidgets('회원 정보를 고치면 남은 PT 횟수와 몸 상태가 회원 타일에 뜨고, 수업을 완료하면 횟수가 준다', (
    tester,
  ) async {
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '체중 감량');

    // 회원 상세에서 정보 수정
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('회원 정보 수정'));
    await tester.pumpAndSettle();
    expect(find.text('회원 정보 수정'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('member-name')), '가영이');
    await tester.scrollUntilVisible(
      find.byKey(const Key('member-condition')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('member-pt')), '10');
    await tester.enterText(
      find.byKey(const Key('member-condition')),
      '체중 60kg',
    );
    await tester.tap(find.text('수정 저장'));
    await tester.pumpAndSettle();
    expect(find.text('가영이'), findsOneWidget);
    expect(find.text('남은 PT 10회'), findsOneWidget);
    expect(find.text('몸 상태: 체중 60kg'), findsOneWidget);

    // 회원 탭의 타일에도 보인다
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('PT 10회'), findsOneWidget);
    expect(find.text('체중 60kg'), findsOneWidget);

    // 일정에서 수업을 완료하면 하나 줄고, 취소하면 돌아온다
    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('일정 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('일정 저장'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('수업 완료'));
    await tester.pumpAndSettle();
    expect(find.text('수업 완료, 남은 PT 9회'), findsOneWidget);
    expect(find.text('오늘 수업 1건, 완료 1건'), findsOneWidget);

    await tester.tap(find.byTooltip('수업 완료 취소'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('회원'));
    await tester.pumpAndSettle();
    expect(find.text('PT 10회'), findsOneWidget);
  });

  testWidgets('회원을 삭제하면 목록과 일정에서 함께 사라진다', (tester) async {
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '체중 감량');
    await addMember(tester, '나은', '체력 향상');

    // 가영의 일정을 하나 잡아 둔다
    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('일정 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('가영'));
    await tester.tap(find.text('일정 저장'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('회원'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();

    // 취소하면 그대로 남는다
    await tester.tap(find.byTooltip('회원 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('가영 회원을 삭제할까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(find.text('목표 체중 감량'), findsOneWidget);

    await tester.tap(find.byTooltip('회원 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '회원 삭제'));
    await tester.pumpAndSettle();

    // 회원 목록으로 돌아오고, 가영만 사라진다
    expect(find.text('가영'), findsNothing);
    expect(find.text('나은'), findsOneWidget);
    expect(find.text('1명'), findsOneWidget);

    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();
    expect(find.text('잡힌 일정이 없어요'), findsOneWidget);
  });

  testWidgets('그냥 켜면 예시 회원, 기록, 일정이 들어 있고 홈에 오늘 할 일이 모인다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FitieumApp());
    await tester.tap(find.text('트레이너로 시작'));
    await tester.pumpAndSettle();

    // 홈 탭: 오늘 수업 두 건과 챙길 회원(남은 PT 3회, 기록 없는 회원)이 보인다
    expect(find.text('오늘 수업'), findsOneWidget);
    expect(find.text('2건 중 0건 완료'), findsOneWidget);
    expect(find.text('챙길 회원'), findsOneWidget);
    expect(find.text('남은 PT 3회'), findsOneWidget);
    expect(find.text('아직 기록 없음'), findsOneWidget);
    await tester.tap(find.byTooltip('수업 완료').first);
    await tester.pumpAndSettle();
    expect(find.text('2건 중 1건 완료'), findsOneWidget);

    await tester.tap(find.text('회원'));
    await tester.pumpAndSettle();
    expect(find.text('김민수'), findsOneWidget);
    expect(find.text('5명, 오늘 기록 2명'), findsOneWidget);

    // 홈에서 완료한 수업이 일정 탭에도 그대로 보인다
    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();
    expect(find.text('오늘 수업 2건, 완료 1건'), findsOneWidget);
  });

  testWidgets('개인회원은 이름과 목표를 적고 바로 자기 기록을 남긴다', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('개인회원으로 시작'));
    await tester.pumpAndSettle();
    expect(find.text('내 정보'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('member-name')), '한지우');
    await tester.ensureVisible(find.text('체력 향상'));
    await tester.tap(find.text('체력 향상'));

    // 헬스장을 검색해서 고르고, 트레이너 이름을 적는다
    await tester.ensureVisible(find.byKey(const Key('solo-gym')));
    await tester.enterText(find.byKey(const Key('solo-gym')), '역삼');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('바른핏 휘트니스 역삼점'));
    await tester.tap(find.text('바른핏 휘트니스 역삼점'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('solo-trainer')));
    await tester.enterText(find.byKey(const Key('solo-trainer')), '김민수');

    await tester.tap(find.text('시작하기'));
    await tester.pumpAndSettle();
    expect(find.text('한지우'), findsOneWidget);
    expect(find.text('목표 체력 향상'), findsOneWidget);
    expect(find.text('바른핏 휘트니스 역삼점, 김민수 트레이너'), findsOneWidget);

    // 무게를 비우면 맨몸 운동으로 기록된다
    await addWorkout(tester, '푸시업', kg: '');
    expect(find.text('푸시업'), findsOneWidget);
    expect(find.text('1종목'), findsOneWidget);

    // 처음 화면으로 나갔다 와도 내 기록이 남아 있다
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('개인회원으로 시작'));
    await tester.pumpAndSettle();
    expect(find.text('푸시업'), findsOneWidget);

    // 트레이너의 회원 목록에는 섞이지 않는다
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('트레이너로 시작'));
    await tester.pumpAndSettle();
    expect(find.text('오늘은 수업이 없어요.\n일정 탭에서 수업을 잡아 주세요.'), findsOneWidget);
    await tester.tap(find.text('회원'));
    await tester.pumpAndSettle();
    expect(find.text('아직 회원이 없어요'), findsOneWidget);
  });
}
