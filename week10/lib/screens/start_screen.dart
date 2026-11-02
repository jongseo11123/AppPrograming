import 'package:flutter/material.dart';

import '../models/member_store.dart';
import '../theme/app_theme.dart';
import 'trainer_home_screen.dart';

/// 시작 화면: 앱 이름, 소개 문구, 역할 선택 버튼 2개.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key, required this.store});

  final MemberStore store;

  Future<void> _startAsTrainer(BuildContext context) async {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _TrainerNameDialog(),
    );
    if (name == null || !context.mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TrainerHomeScreen(store: store, trainerName: name),
      ),
    );
  }

  void _startAsMember(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('회원 화면은 준비 중입니다')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            kPagePadding,
            0,
            kPagePadding,
            kPagePadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(
                          Icons.fitness_center,
                          size: 36,
                          color: AppColors.accent,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'PT노트',
                          style: TextStyle(
                            fontSize: 40,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          '회원의 운동 기록과 식단을 한 화면에.\n수업 전에 바로 확인하세요.',
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.55,
                            color: AppColors.textSub,
                          ),
                        ),
                        SizedBox(height: 36),
                        _LogSheetPreview(),
                      ],
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: () => _startAsTrainer(context),
                child: const Text('트레이너로 시작'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => _startAsMember(context),
                child: const Text('회원으로 시작'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 앱이 무엇을 하는지 보여 주는 운동일지 한 장 (예시 그림, 실제 데이터 아님).
class _LogSheetPreview extends StatelessWidget {
  const _LogSheetPreview();

  static const _rows = [
    ('스쿼트', '60kg', '10회', '4세트'),
    ('벤치프레스', '40kg', '12회', '3세트'),
    ('데드리프트', '80kg', '8회', '3세트'),
  ];

  @override
  Widget build(BuildContext context) {
    const numberStyle = TextStyle(
      fontSize: 14,
      color: AppColors.textSub,
      fontFeatures: [FontFeature.tabularFigures()],
    );

    return ExcludeSemantics(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '운동일지 예시',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 6),
              for (final (index, row) in _rows.indexed) ...[
                if (index > 0) const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          row.$1,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          row.$2,
                          textAlign: TextAlign.right,
                          style: numberStyle,
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          row.$3,
                          textAlign: TextAlign.right,
                          style: numberStyle,
                        ),
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          row.$4,
                          textAlign: TextAlign.right,
                          style: numberStyle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 트레이너 이름을 입력받는 다이얼로그. 빈 값이면 오류를 보여 준다.
class _TrainerNameDialog extends StatefulWidget {
  const _TrainerNameDialog();

  @override
  State<_TrainerNameDialog> createState() => _TrainerNameDialogState();
}

class _TrainerNameDialogState extends State<_TrainerNameDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      // 오류가 났을 때 바로 다시 입력할 수 있게 입력 칸에 커서를 둔다.
      _focusNode.requestFocus();
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        '트레이너 이름',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: '이름',
            hintText: '예: 김민수',
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? '이름을 입력하세요' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        TextButton(onPressed: _submit, child: const Text('시작하기')),
      ],
    );
  }
}
