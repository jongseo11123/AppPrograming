import 'package:flutter/material.dart';

import 'models/member_store.dart';
import 'models/sample_data.dart';
import 'screens/start_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/phone_frame.dart';

void main() {
  runApp(const FitieumApp());
}

class FitieumApp extends StatefulWidget {
  const FitieumApp({super.key, this.store});

  /// 쓸 저장소. 주지 않으면 예시 회원과 기록이 들어 있는 상태로 시작한다.
  /// 빈 상태로 시작하려면 `MemberStore()`를 넘긴다.
  final MemberStore? store;

  @override
  State<FitieumApp> createState() => _FitieumAppState();
}

class _FitieumAppState extends State<FitieumApp> {
  // 앱이 켜져 있는 동안 회원 데이터를 들고 있는 저장소.
  late final MemberStore _store = widget.store ?? buildSampleStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '핏이음',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // 모든 화면(다이얼로그, 바텀시트 포함)을 폰 너비 안에 가둔다.
      builder: (context, child) => PhoneFrame(child: child!),
      home: StartScreen(store: _store),
    );
  }
}
