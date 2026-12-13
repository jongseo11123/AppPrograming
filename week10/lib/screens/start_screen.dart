import 'package:flutter/material.dart';

import '../models/member_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_controls.dart';
import 'add_member_screen.dart';
import 'member_detail_screen.dart';
import 'trainer_home_screen.dart';

/// 시작 화면(표지): 앱 이름과 한 줄 소개, 트레이너 / 개인회원 선택뿐이다.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key, required this.store});

  final MemberStore store;

  void _startAsTrainer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TrainerHomeScreen(store: store)),
    );
  }

  /// 처음이면 이름과 목표를 받고, 이미 적었으면 바로 내 기록으로 간다.
  void _startAsSolo(BuildContext context) {
    final me = store.me;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => me == null
            ? AddMemberScreen(store: store, solo: true)
            : MemberDetailScreen(store: store, member: me, solo: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.page,
                    28,
                    AppSize.page,
                    20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(flex: 2),
                      // "이음"만 파랗게 적는다.
                      Text.rich(
                        TextSpan(
                          text: '핏',
                          children: [
                            TextSpan(
                              text: '이음',
                              style: AppText.brand.copyWith(
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                        style: AppText.brand,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '트레이너와 회원이 함께 쓰는 운동 일지',
                        style: AppText.body.copyWith(color: AppColors.sub),
                      ),
                      const Spacer(flex: 3),
                      const SizedBox(height: 32),
                      PrimaryButton(
                        label: '트레이너로 시작',
                        onPressed: () => _startAsTrainer(context),
                      ),
                      const SizedBox(height: 10),
                      SecondaryButton(
                        label: '개인회원으로 시작',
                        onPressed: () => _startAsSolo(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
