import 'package:flutter/material.dart';

/// 핏이음 디자인 값. 방향: "기록표와 파랑".
/// 흰 바탕에 운동 기록을 표처럼 줄 맞춰 적는다 (운동 | 무게 | 횟수 | 세트).
/// 힘을 주는 곳은 세 가지뿐이다: 오른쪽에 줄 맞춘 큰 무게 숫자, 파란 일주일 달력 칸, 파란 주 버튼.
class AppColors {
  static const ground = Color(0xFFFFFFFF);

  /// 글자. 흰 바탕 위 17:1.
  static const ink = Color(0xFF0F1222);

  /// 보조 글자. 흰 바탕 위 6.0:1.
  static const sub = Color(0xFF5B6270);

  static const line = Color(0xFFE6E8EC);

  /// 고르지 않은 칸의 테두리. 흰 바탕 위 3.2:1.
  static const edge = Color(0xFF8A909C);

  static const field = Color(0xFFF3F4F6);

  static const danger = Color(0xFFB3261E);

  /// 파랑. 주 버튼의 면, 기록한 날의 달력 칸, 고른 탭의 밑줄. 그 위 글자는 흰색(5.9:1).
  static const accent = Color(0xFF2B4BFF);

  /// 흰 바탕 위에 글자로 쓰는 파랑. 5.9:1.
  static const accentInk = Color(0xFF2B4BFF);

  /// 오늘 날짜 줄과 방금 저장한 줄에 까는 옅은 파랑. 그 위 먹색 글자 16:1.
  static const tint = Color(0xFFEDF0FF);

  /// 꺼진 눈금.
  static const off = Color(0xFFDFE2E7);

  /// 먹색이나 빨간 면 위의 글자.
  static const onInk = Color(0xFFFFFFFF);

  /// 넓은 창에서 폰 바깥에 보이는 색.
  static const outside = Color(0xFFE3E5E9);
}

const _tabular = [FontFeature.tabularFigures()];

class AppText {
  static const brand = TextStyle(
    fontSize: 48,
    height: 1.1,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.6,
    color: AppColors.ink,
  );
  static const display = TextStyle(
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.7,
    color: AppColors.ink,
  );

  /// 일주일 달력 칸의 날짜 숫자.
  static const dayNumber = TextStyle(
    fontSize: 15,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const title = TextStyle(
    fontSize: 20,
    height: 1.3,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    color: AppColors.ink,
  );
  static const row = TextStyle(
    fontSize: 17,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.ink,
  );
  static const body = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );
  static const sub = TextStyle(
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: AppColors.sub,
    fontFeatures: _tabular,
  );
  static const label = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );

  /// 식 맨 앞의 무게 숫자.
  static const figureLead = TextStyle(
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );

  /// 횟수와 세트, 입력 칸의 숫자, 시각.
  static const figure = TextStyle(
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const caption = TextStyle(
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.sub,
  );
  static const button = TextStyle(
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.w800,
  );
}

class AppSize {
  static const double page = 20;

  /// 버튼의 모서리. 입력 칸과 선택 칸은 2 작게 쓴다.
  static const double radius = 10;
  static const double control = 54;

  /// 기록표에서 무게 칸과 횟수·세트 칸의 폭.
  static const double weightCol = 92;
  static const double countCol = 52;

  /// 일주일 달력 칸 하나의 크기.
  static const double dayCell = 34;
}
