import 'package:flutter/material.dart';

import '../models/member.dart';
import '../models/member_store.dart';
import '../theme/app_theme.dart';
import '../widgets/date_stepper.dart';

/// 회원 추가 화면: 이름(필수), 목표, 메모.
/// 저장에 성공하면 추가된 [Member]를 들고 이전 화면으로 돌아간다.
class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key, required this.store});

  final MemberStore store;

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _memo = TextEditingController();
  Goal _goal = Goal.lose;

  @override
  void dispose() {
    _name.dispose();
    _memo.dispose();
    super.dispose();
  }

  void _save() {
    // 이름이 비어 있으면 오류만 보여 주고 저장하지 않는다.
    if (!_formKey.currentState!.validate()) return;

    final member = widget.store.addMember(
      name: _name.text.trim(),
      goal: _goal,
      memo: _memo.text.trim(),
    );
    Navigator.of(context).pop(member);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('새 회원')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    kPagePadding,
                    12,
                    kPagePadding,
                    kPagePadding,
                  ),
                  children: [
                    const FieldLabel('이름'),
                    TextFormField(
                      controller: _name,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(hintText: '회원 이름'),
                      validator: (value) =>
                          (value ?? '').trim().isEmpty ? '이름을 입력하세요' : null,
                    ),
                    const SizedBox(height: 24),
                    const FieldLabel('목표'),
                    SegmentedButton<Goal>(
                      showSelectedIcon: false,
                      segments: [
                        for (final goal in Goal.values)
                          ButtonSegment(value: goal, label: Text(goal.label)),
                      ],
                      selected: {_goal},
                      onSelectionChanged: (selection) =>
                          setState(() => _goal = selection.first),
                    ),
                    const SizedBox(height: 24),
                    const FieldLabel('메모 (선택)'),
                    TextFormField(
                      controller: _memo,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: '부상 이력, 주의할 점 등',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  kPagePadding,
                  8,
                  kPagePadding,
                  kPagePadding,
                ),
                child: FilledButton(onPressed: _save, child: const Text('저장')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
