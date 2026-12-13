---
name: flutter-screen-check
description: week10 Flutter 앱(핏이음)의 화면을 바꾼 뒤 점검하는 순서. analyze, test, 폰 크기 화면 캡처, 크롬 실행까지 차례로 한다. 화면이나 디자인을 고쳤을 때 쓴다.
---

# 화면 점검 순서

모든 명령은 `week10` 폴더에서 실행한다. 앞 단계가 통과해야 다음으로 간다.

## 1. 정적 검사
`flutter analyze` 결과가 "No issues found"여야 한다. 경고가 하나라도 있으면 고치고 다시 돌린다.

## 2. 테스트
`flutter test`가 전부 통과해야 한다. 실패하면 화면 문구나 동작이 바뀐 것인지, 버그인지 먼저 가린다. 의도한 변경이면 테스트를 새 동작에 맞게 고친다.

## 3. 화면 캡처
디버그 웹 실행은 자동으로 화면을 찍기 어렵다. 임시 테스트로 캡처한다.

1. `test/tmp_capture_test.dart`를 만든다.
   - `FontLoader`로 `assets/fonts/SUIT-*.ttf` 네 굵기와 Flutter SDK의 `materialicons-regular.otf`를 불러온다. 불러오지 않으면 글자가 네모로 찍힌다.
   - 화면 크기는 390x844(폰)로 맞춘다.
   - 확인할 화면까지 눌러 간 뒤 `expectLater(find.byType(MaterialApp), matchesGoldenFile('tmp_cap/이름.png'))`로 찍는다.
2. `flutter test test/tmp_capture_test.dart --update-goldens`로 실행한다.
3. `test/tmp_cap/`의 PNG를 열어 직접 본다.

## 4. 캡처에서 볼 것
- 글자가 잘리거나 겹치지 않는가
- 한 단어가 어색하게 다음 줄로 넘어가지 않는가
- 빈 상태(회원 없음, 기록 없음, 일정 없음) 화면도 찍었는가
- 색이 `DESIGN.md`의 쓰임과 맞는가

## 5. 정리
`test/tmp_capture_test.dart`, `test/tmp_cap/`, `test/failures/`를 지운다. 남겨 두면 `flutter test`가 실패한다.

## 6. 크롬 실행
`flutter run -d chrome`으로 띄워 사용자가 직접 눌러 볼 수 있게 한다. 캡처로 확인하지 못한 것(움직임, 직접 눌러 본 흐름)은 못 했다고 보고한다.
