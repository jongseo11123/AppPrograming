// 완료 기준(AC1~AC5)을 화면을 직접 눌러 확인하는 위젯 테스트.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week10/main.dart';

Future<void> enterTrainerHome(WidgetTester tester) async {
  await tester.pumpWidget(const PtNoteApp());
  await tester.tap(find.text('트레이너로 시작'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField), '김코치');
  await tester.tap(find.text('시작하기'));
  await tester.pumpAndSettle();
}

Future<void> addMember(WidgetTester tester, String name, String goal) async {
  await tester.tap(find.text('회원 추가'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).first, name);
  await tester.tap(find.text(goal));
  await tester.tap(find.text('저장'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC5: 회원으로 시작을 누르면 준비 중 안내가 뜬다', (tester) async {
    await tester.pumpWidget(const PtNoteApp());
    await tester.tap(find.text('회원으로 시작'));
    await tester.pump();
    expect(find.text('회원 화면은 준비 중입니다'), findsOneWidget);
  });

  testWidgets('트레이너 이름이 비어 있으면 오류가 뜨고 넘어가지 않는다', (tester) async {
    await tester.pumpWidget(const PtNoteApp());
    await tester.tap(find.text('트레이너로 시작'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('시작하기'));
    await tester.pumpAndSettle();
    expect(find.text('이름을 입력하세요'), findsOneWidget);
    expect(find.textContaining('트레이너님'), findsNothing);
  });

  testWidgets('AC3 → AC1: 빈 상태 안내가 보이고, 저장하면 목록에 추가된다', (tester) async {
    await enterTrainerHome(tester);
    expect(find.text('김코치 트레이너님'), findsOneWidget);
    expect(find.text('등록된 회원이 없습니다'), findsOneWidget);

    await addMember(tester, '박지수', '증량');
    expect(find.text('등록된 회원이 없습니다'), findsNothing);
    expect(find.text('박지수'), findsOneWidget);
    expect(find.text('증량'), findsOneWidget);
  });

  testWidgets('AC2: 이름을 비우고 저장하면 오류가 뜨고 저장되지 않는다', (tester) async {
    await enterTrainerHome(tester);
    await tester.tap(find.text('회원 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(find.text('이름을 입력하세요'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('등록된 회원이 없습니다'), findsOneWidget);
  });

  testWidgets('AC4: 회원 A의 운동 기록은 회원 A 상세에만 보인다', (tester) async {
    await enterTrainerHome(tester);
    await addMember(tester, '가영', '감량');
    await addMember(tester, '나은', '체력');

    // 회원 A(가영)에 운동 기록 추가
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();
    expect(find.text('운동 기록이 없습니다'), findsOneWidget);
    await tester.tap(find.text('운동 기록 추가'));
    await tester.pumpAndSettle();

    // 숫자가 아니면 오류
    await tester.enterText(find.widgetWithText(TextFormField, '운동 이름'), '스쿼트');
    await tester.enterText(find.widgetWithText(TextFormField, '무게'), '무겁게');
    await tester.enterText(find.widgetWithText(TextFormField, '횟수'), '10');
    await tester.enterText(find.widgetWithText(TextFormField, '세트'), '3');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(find.text('숫자만 입력'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '무게'), '60');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsOneWidget);
    expect(find.textContaining('운동 기록 1건', findRichText: true), findsOneWidget);

    // 회원 B(나은)에는 보이지 않는다
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('나은'));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsNothing);
    expect(find.text('운동 기록이 없습니다'), findsOneWidget);

    // 다시 회원 A로 돌아가면 그대로 있고, 밀어서 삭제된다
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('가영'));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsOneWidget);
    await tester.drag(find.text('스쿼트'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('스쿼트'), findsNothing);
    expect(find.text('운동 기록이 없습니다'), findsOneWidget);
  });
}
