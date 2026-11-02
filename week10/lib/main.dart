import 'package:flutter/material.dart';

import 'models/member_store.dart';
import 'screens/start_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/phone_frame.dart';

void main() {
  runApp(const PtNoteApp());
}

class PtNoteApp extends StatefulWidget {
  const PtNoteApp({super.key});

  @override
  State<PtNoteApp> createState() => _PtNoteAppState();
}

class _PtNoteAppState extends State<PtNoteApp> {
  // 앱이 켜져 있는 동안 회원 데이터를 들고 있는 저장소.
  // 예시 회원 없이 빈 상태로 시작한다.
  final MemberStore _store = MemberStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PT노트',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // 모든 화면(다이얼로그, 바텀시트 포함)을 폰 너비 안에 가둔다.
      builder: (context, child) => PhoneFrame(child: child!),
      home: StartScreen(store: _store),
    );
  }
}
