import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lesson_note.dart';
import '../models/meal_record.dart';
import '../models/member.dart';
import '../models/pt_session.dart';
import '../models/workout_record.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import 'app_controls.dart';

/// 운동 기록을 적는 바텀시트. 저장하면 기록을 돌려준다.
Future<WorkoutRecord?> showWorkoutSheet(BuildContext context) =>
    showModalBottomSheet<WorkoutRecord>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _WorkoutSheet(),
    );

/// 식단 기록을 적는 바텀시트. 저장하면 기록을 돌려준다.
Future<MealRecord?> showMealSheet(BuildContext context) =>
    showModalBottomSheet<MealRecord>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _MealSheet(),
    );

/// 수업 기록을 적는 바텀시트. 저장하면 기록을 돌려준다.
Future<LessonNote?> showLessonSheet(BuildContext context) =>
    showModalBottomSheet<LessonNote>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _LessonSheet(),
    );

/// PT 일정을 잡는 바텀시트. 저장하면 일정을 돌려준다.
Future<PtSession?> showSessionSheet(
  BuildContext context,
  List<Member> members,
) => showModalBottomSheet<PtSession>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _SessionSheet(members: members),
);

/// 시트 공통 틀: 제목, 날짜 고르기, 입력 칸들, 저장 버튼.
/// 키보드가 올라오면 함께 올라간다.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.saveLabel,
    required this.onSave,
    required this.date,
    required this.onDateChanged,
    required this.children,
    this.upcoming = false,
  });

  /// 참이면 앞으로의 날짜를 고른다 (일정). 거짓이면 지난 날짜를 고른다 (기록).
  final bool upcoming;

  final String title;
  final String saveLabel;
  final VoidCallback onSave;
  final DateTime date;
  final ValueChanged<DateTime> onDateChanged;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSize.page, 12, AppSize.page, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppText.title)),
                IconButton(
                  tooltip: '닫기',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppColors.ink),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _DayPicker(
              date: date,
              onChanged: onDateChanged,
              upcoming: upcoming,
            ),
            const SizedBox(height: 20),
            ...children,
            const SizedBox(height: 24),
            PrimaryButton(label: saveLabel, onPressed: onSave),
          ],
        ),
      ),
    );
  }
}

/// 날짜를 하루씩 앞뒤로 옮긴다.
/// 기록은 오늘보다 뒤로 못 가고, 일정([upcoming])은 오늘보다 앞으로 못 간다.
class _DayPicker extends StatelessWidget {
  const _DayPicker({
    required this.date,
    required this.onChanged,
    this.upcoming = false,
  });

  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, today());
    DateTime shifted(int days) =>
        DateTime(date.year, date.month, date.day + days);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(AppSize.radius - 2),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: '하루 전',
            onPressed: upcoming && isToday
                ? null
                : () => onChanged(shifted(-1)),
            disabledColor: AppColors.line,
            color: AppColors.ink,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              '${relativeDay(date)}, ${fullDay(date)}',
              textAlign: TextAlign.center,
              style: AppText.label.copyWith(fontSize: 15),
            ),
          ),
          IconButton(
            tooltip: '하루 뒤',
            onPressed: !upcoming && isToday
                ? null
                : () => onChanged(shifted(1)),
            disabledColor: AppColors.line,
            color: AppColors.ink,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _WorkoutSheet extends StatefulWidget {
  const _WorkoutSheet();

  @override
  State<_WorkoutSheet> createState() => _WorkoutSheetState();
}

class _WorkoutSheetState extends State<_WorkoutSheet> {
  final _name = TextEditingController();
  final _kg = TextEditingController();
  final _reps = TextEditingController(text: '10');
  final _sets = TextEditingController(text: '3');
  DateTime _date = today();
  String? _nameError;
  String? _numberError;

  @override
  void dispose() {
    for (final c in [_name, _kg, _reps, _sets]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final reps = int.tryParse(_reps.text) ?? 0;
    final sets = int.tryParse(_sets.text) ?? 0;
    setState(() {
      _nameError = name.isEmpty ? '운동 이름을 적어 주세요' : null;
      _numberError = reps < 1 || sets < 1 ? '횟수와 세트는 1 이상으로 적어 주세요' : null;
    });
    if (_nameError != null || _numberError != null) return;
    Navigator.of(context).pop(
      WorkoutRecord(
        date: _date,
        name: name,
        // 비워 두면 맨몸 운동.
        weightKg: double.tryParse(_kg.text) ?? 0,
        reps: reps,
        sets: sets,
      ),
    );
  }

  /// 식의 한 칸: 숫자 입력 칸과 그 아래 단위.
  Widget _term(
    String unit,
    TextEditingController c, {
    required String fieldKey,
    bool decimal = false,
  }) {
    return Expanded(
      child: Column(
        children: [
          Semantics(
            label: unit,
            child: TextField(
              key: Key(fieldKey),
              controller: c,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.numberWithOptions(decimal: decimal),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(decimal ? r'^\d{0,3}(\.\d?)?' : r'^\d{0,3}'),
                ),
              ],
              style: AppText.figure,
              decoration: InputDecoration(
                hintText: decimal ? '맨몸' : null,
                hintStyle: AppText.sub.copyWith(fontSize: 15),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          ExcludeSemantics(child: Text(unit, style: AppText.sub)),
        ],
      ),
    );
  }

  static const _times = Padding(
    padding: EdgeInsets.fromLTRB(8, 14, 8, 0),
    child: ExcludeSemantics(
      child: Text('×', style: TextStyle(fontSize: 20, color: AppColors.sub)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: '운동 기록 추가',
      saveLabel: '운동 기록 저장',
      onSave: _save,
      date: _date,
      onDateChanged: (d) => setState(() => _date = d),
      children: [
        FieldLabel('운동 이름', error: _nameError),
        TextField(
          key: const Key('workout-name'),
          controller: _name,
          style: AppText.body,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(hintText: '예: 스쿼트'),
        ),
        const SizedBox(height: 20),
        FieldLabel('무게 × 횟수 × 세트', error: _numberError),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _term('무게 (kg)', _kg, fieldKey: 'workout-kg', decimal: true),
            _times,
            _term('횟수', _reps, fieldKey: 'workout-reps'),
            _times,
            _term('세트', _sets, fieldKey: 'workout-sets'),
          ],
        ),
      ],
    );
  }
}

class _MealSheet extends StatefulWidget {
  const _MealSheet();

  @override
  State<_MealSheet> createState() => _MealSheetState();
}

class _MealSheetState extends State<_MealSheet> {
  final _content = TextEditingController();
  MealType _type = MealType.breakfast;
  DateTime _date = today();
  String? _error;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  void _save() {
    final content = _content.text.trim();
    if (content.isEmpty) {
      setState(() => _error = '먹은 것을 적어 주세요');
      return;
    }
    Navigator.of(context)
        .pop(MealRecord(date: _date, type: _type, content: content));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: '식단 기록 추가',
      saveLabel: '식단 기록 저장',
      onSave: _save,
      date: _date,
      onDateChanged: (d) => setState(() => _date = d),
      children: [
        const FieldLabel('어느 칸에 담을까요?'),
        PickGrid(
          labels: [for (final t in MealType.values) t.label],
          selected: _type.label,
          onPick: (label) => setState(
            () => _type = MealType.values.firstWhere((t) => t.label == label),
          ),
        ),
        const SizedBox(height: 20),
        FieldLabel('먹은 것', error: _error),
        TextField(
          key: const Key('meal-content'),
          controller: _content,
          style: AppText.body,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(hintText: '예: 닭가슴살 샐러드, 고구마 1개'),
        ),
      ],
    );
  }
}

class _LessonSheet extends StatefulWidget {
  const _LessonSheet();

  @override
  State<_LessonSheet> createState() => _LessonSheetState();
}

class _LessonSheetState extends State<_LessonSheet> {
  final _content = TextEditingController();
  DateTime _date = today();
  String? _error;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  void _save() {
    final content = _content.text.trim();
    if (content.isEmpty) {
      setState(() => _error = '수업 내용을 적어 주세요');
      return;
    }
    Navigator.of(context).pop(LessonNote(date: _date, content: content));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: '수업 기록 추가',
      saveLabel: '수업 기록 저장',
      onSave: _save,
      date: _date,
      onDateChanged: (d) => setState(() => _date = d),
      children: [
        FieldLabel('수업 내용', error: _error),
        TextField(
          key: const Key('lesson-content'),
          controller: _content,
          style: AppText.body,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: '예: 하체. 스쿼트 자세 교정, 다음에 5kg 올리기',
          ),
        ),
      ],
    );
  }
}

class _SessionSheet extends StatefulWidget {
  const _SessionSheet({required this.members});

  final List<Member> members;

  @override
  State<_SessionSheet> createState() => _SessionSheetState();
}

class _SessionSheetState extends State<_SessionSheet> {
  static const _step = 30;
  static const _earliest = 6 * 60;
  static const _latest = 23 * 60;

  final _memo = TextEditingController();
  Member? _member;
  DateTime _date = today();

  /// 하루 중 몇 분째인지. 처음에는 다음 정각.
  late int _minutes = ((DateTime.now().hour + 1) * 60).clamp(
    _earliest,
    _latest,
  );
  String? _error;

  DateTime get _start => DateTime(
    _date.year,
    _date.month,
    _date.day,
    _minutes ~/ 60,
    _minutes % 60,
  );

  @override
  void initState() {
    super.initState();
    if (widget.members.length == 1) _member = widget.members.first;
  }

  @override
  void dispose() {
    _memo.dispose();
    super.dispose();
  }

  void _save() {
    final member = _member;
    if (member == null) {
      setState(() => _error = '회원을 골라 주세요');
      return;
    }
    Navigator.of(context)
        .pop(PtSession(member: member, start: _start, memo: _memo.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'PT 일정 추가',
      saveLabel: '일정 저장',
      onSave: _save,
      date: _date,
      onDateChanged: (d) => setState(() => _date = d),
      upcoming: true,
      children: [
        const FieldLabel('시작 시각'),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(AppSize.radius - 2),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: '30분 앞으로',
                onPressed: _minutes <= _earliest
                    ? null
                    : () => setState(() => _minutes -= _step),
                disabledColor: AppColors.line,
                color: AppColors.ink,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  formatTime(_start),
                  textAlign: TextAlign.center,
                  style: AppText.figure.copyWith(fontSize: 20),
                ),
              ),
              IconButton(
                tooltip: '30분 뒤로',
                onPressed: _minutes >= _latest
                    ? null
                    : () => setState(() => _minutes += _step),
                disabledColor: AppColors.line,
                color: AppColors.ink,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FieldLabel('회원', error: _error),
        PickGrid(
          labels: [for (final m in widget.members) m.name],
          selected: _member?.name,
          onPick: (name) => setState(() {
            _member = widget.members.firstWhere((m) => m.name == name);
            _error = null;
          }),
        ),
        const SizedBox(height: 20),
        const FieldLabel('메모 (선택)'),
        TextField(
          key: const Key('session-memo'),
          controller: _memo,
          style: AppText.body,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(hintText: '예: 하체, 무릎 상태 먼저 확인'),
        ),
      ],
    );
  }
}
