import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gym.dart';
import '../models/member.dart';
import '../models/member_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_controls.dart';
import 'member_detail_screen.dart';

/// 회원 추가와 회원 정보 수정: 이름, 목표, 남은 PT 횟수, 몸 상태, 메모.
/// [member]를 주면 그 회원의 정보를 고치는 화면이 된다.
/// [solo]면 개인회원이 자기 정보를 적는 화면으로 쓴다. PT 횟수·몸 상태·메모 대신
/// 다니는 헬스장과 담당 트레이너를 적고, 처음 저장하면 내 기록으로 넘어간다.
class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({
    super.key,
    required this.store,
    this.solo = false,
    this.member,
  });

  final MemberStore store;
  final bool solo;
  final Member? member;

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  late final Member? _editing = widget.member;

  late final _name = TextEditingController(text: _editing?.name)
    ..addListener(() => setState(() {}));
  late final _customGoal = TextEditingController(
    text: _goal == null ? _editing?.goal : null,
  );
  late final _memo = TextEditingController(text: _editing?.memo);
  late final _pt = TextEditingController(text: _editing?.ptLeft?.toString());
  late final _condition = TextEditingController(text: _editing?.condition);
  late final _gym = TextEditingController(text: _editing?.gym);
  late final _trainer = TextEditingController(text: _editing?.trainerName);

  /// 보기에서 고른 목표. 직접 적은 목표를 고치는 중이면 null.
  late String? _goal = goalPresets.contains(_editing?.goal)
      ? _editing?.goal
      : null;
  String? _nameError;
  String? _goalError;

  String get _title {
    if (_editing != null) return widget.solo ? '내 정보 수정' : '회원 정보 수정';
    return widget.solo ? '내 정보' : '회원 추가';
  }

  String get _saveLabel {
    if (_editing != null) return '수정 저장';
    return widget.solo ? '시작하기' : '회원 저장';
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _customGoal,
      _memo,
      _pt,
      _condition,
      _gym,
      _trainer,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final typed = _customGoal.text.trim();
    final goal = typed.isNotEmpty ? typed : _goal;
    setState(() {
      _nameError = name.isEmpty ? '이름을 적어 주세요' : null;
      _goalError = goal == null ? '하나를 고르거나 직접 적어 주세요' : null;
    });
    if (name.isEmpty || goal == null) return;

    final store = widget.store;
    final ptLeft = int.tryParse(_pt.text);
    final condition = _condition.text.trim();
    final memo = _memo.text.trim();
    final gym = _gym.text.trim();
    final trainer = _trainer.text.trim();

    final editing = _editing;
    if (editing != null) {
      store.updateMember(
        editing,
        name: name,
        goal: goal,
        tone: editing.tone,
        memo: memo,
        ptLeft: ptLeft,
        condition: condition,
        gym: gym,
        trainerName: trainer,
      );
      Navigator.of(context).pop(editing);
      return;
    }

    if (widget.solo) {
      final me = store.setMe(
        name: name,
        goal: goal,
        gym: gym,
        trainerName: trainer,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              MemberDetailScreen(store: store, member: me, solo: true),
        ),
      );
      return;
    }

    final member = store.addMember(
      name: name,
      goal: goal,
      memo: memo,
      ptLeft: ptLeft,
      condition: condition,
    );
    Navigator.of(context).pop(member);
  }

  @override
  Widget build(BuildContext context) {
    final typed = _customGoal.text.trim();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TopBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.page,
                  0,
                  AppSize.page,
                  24,
                ),
                children: [
                  Text(_title, style: AppText.display),
                  const SizedBox(height: 24),
                  FieldLabel('이름', error: _nameError),
                  TextField(
                    key: const Key('member-name'),
                    controller: _name,
                    style: AppText.body,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(hintText: '예: 김민수'),
                  ),
                  const SizedBox(height: 24),
                  FieldLabel('목표', error: _goalError),
                  PickGrid(
                    labels: goalPresets,
                    selected: typed.isEmpty ? _goal : null,
                    onPick: (g) => setState(() {
                      _goal = g;
                      _customGoal.clear();
                      _goalError = null;
                    }),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('member-goal-custom'),
                    controller: _customGoal,
                    style: AppText.body,
                    onChanged: (_) => setState(() => _goalError = null),
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      hintText: '직접 적기 (예: 바디프로필 준비)',
                    ),
                  ),
                  if (widget.solo) ..._soloFields() else ..._trainerFields(),
                ],
              ),
            ),
            BottomAction(
              child: PrimaryButton(label: _saveLabel, onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }

  /// 트레이너가 회원에 대해 적는 칸: 남은 PT 횟수, 몸 상태, 메모.
  List<Widget> _trainerFields() => [
    const SizedBox(height: 24),
    const FieldLabel('남은 PT 횟수 (선택)'),
    TextField(
      key: const Key('member-pt'),
      controller: _pt,
      style: AppText.body,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}'))],
      decoration: const InputDecoration(hintText: '예: 20', suffixText: '회'),
    ),
    const SizedBox(height: 24),
    const FieldLabel('몸 상태 (선택)'),
    TextField(
      key: const Key('member-condition'),
      controller: _condition,
      style: AppText.body,
      minLines: 1,
      maxLines: 3,
      decoration: const InputDecoration(hintText: '예: 체중 72kg, 허리 통증 있음'),
    ),
    const SizedBox(height: 24),
    const FieldLabel('메모 (선택)'),
    TextField(
      key: const Key('member-memo'),
      controller: _memo,
      style: AppText.body,
      minLines: 2,
      maxLines: 4,
      decoration: const InputDecoration(hintText: '예: 왼쪽 무릎 수술 이력, 스쿼트는 가볍게'),
    ),
  ];

  /// 개인회원이 자기에 대해 적는 칸: 다니는 헬스장, 담당 트레이너.
  List<Widget> _soloFields() => [
    const SizedBox(height: 24),
    const FieldLabel('다니는 헬스장 (선택)'),
    TextField(
      key: const Key('solo-gym'),
      controller: _gym,
      style: AppText.body,
      onChanged: (_) => setState(() {}),
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: '헬스장 이름이나 지역으로 찾기',
        prefixIcon: Icon(Icons.search, color: AppColors.sub),
      ),
    ),
    _GymResults(
      query: _gym.text,
      onPick: (gym) => setState(() {
        _gym.text = gym.name;
        FocusScope.of(context).unfocus();
      }),
    ),
    const SizedBox(height: 24),
    const FieldLabel('담당 트레이너 (선택)'),
    TextField(
      key: const Key('solo-trainer'),
      controller: _trainer,
      style: AppText.body,
      keyboardType: TextInputType.name,
      textInputAction: TextInputAction.done,
      decoration: const InputDecoration(hintText: '트레이너 이름 (예: 김민수)'),
    ),
  ];
}

/// 헬스장 검색 결과. 하나를 누르면 그 이름이 칸에 들어간다.
class _GymResults extends StatelessWidget {
  const _GymResults({required this.query, required this.onPick});

  final String query;
  final ValueChanged<Gym> onPick;

  @override
  Widget build(BuildContext context) {
    final q = query.trim();
    // 이미 목록에서 고른 이름이면 결과를 다시 보여 주지 않는다.
    if (q.isEmpty || sampleGyms.any((g) => g.name == q)) {
      return const SizedBox();
    }
    final found = searchGyms(q);
    if (found.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('목록에 없는 곳이에요. 적은 이름 그대로 저장돼요.', style: AppText.sub),
      );
    }
    return Column(
      children: [
        for (final gym in found) ...[
          if (gym != found.first) const Hairline(),
          InkWell(
            onTap: () => onPick(gym),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              child: Row(
                children: [
                  Expanded(child: Text(gym.name, style: AppText.row)),
                  const SizedBox(width: 8),
                  Text(gym.area, style: AppText.sub),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
