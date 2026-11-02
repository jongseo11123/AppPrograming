import 'package:flutter/material.dart';

import '../models/meal_record.dart';
import '../models/workout_record.dart';
import '../theme/app_theme.dart';
import '../utils/date_utils.dart';
import 'date_stepper.dart';

/// 바텀시트 공통 틀: 제목, 내용, 저장 버튼. 키보드가 올라오면 함께 밀려 올라간다.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.formKey,
    required this.onSave,
    required this.children,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            kPagePadding,
            0,
            kPagePadding,
            kPagePadding,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 20),
                ...children,
                const SizedBox(height: 24),
                FilledButton(onPressed: onSave, child: const Text('저장')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 운동 기록 추가 바텀시트. 저장하면 [WorkoutRecord]를 돌려준다.
class WorkoutSheet extends StatefulWidget {
  const WorkoutSheet({super.key});

  static Future<WorkoutRecord?> show(BuildContext context) {
    return showModalBottomSheet<WorkoutRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const WorkoutSheet(),
    );
  }

  @override
  State<WorkoutSheet> createState() => _WorkoutSheetState();
}

class _WorkoutSheetState extends State<WorkoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _weight = TextEditingController();
  final _reps = TextEditingController();
  final _sets = TextEditingController();
  DateTime _date = today();

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _reps.dispose();
    _sets.dispose();
    super.dispose();
  }

  // 무게: 0 이상의 숫자 (소수 허용, 맨몸 운동은 0)
  String? _validateWeight(String? value) {
    final number = double.tryParse((value ?? '').trim());
    if (number == null || number < 0) return '숫자만 입력';
    return null;
  }

  // 횟수·세트: 1 이상의 정수
  String? _validateCount(String? value) {
    final number = int.tryParse((value ?? '').trim());
    if (number == null || number < 1) return '숫자만 입력';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      WorkoutRecord(
        date: _date,
        name: _name.text.trim(),
        weightKg: double.parse(_weight.text.trim()),
        reps: int.parse(_reps.text.trim()),
        sets: int.parse(_sets.text.trim()),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String suffix,
    required FormFieldValidator<String> validator,
    bool decimal = false,
    bool last = false,
  }) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: last ? (_) => _save() : null,
        decoration: InputDecoration(labelText: label, suffixText: suffix),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: '운동 기록',
      formKey: _formKey,
      onSave: _save,
      children: [
        const FieldLabel('날짜'),
        DateStepper(
          date: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _name,
          autofocus: true,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: '운동 이름',
            hintText: '예: 스쿼트',
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? '운동 이름을 입력하세요' : null,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _numberField(
              controller: _weight,
              label: '무게',
              suffix: 'kg',
              validator: _validateWeight,
              decimal: true,
            ),
            const SizedBox(width: 8),
            _numberField(
              controller: _reps,
              label: '횟수',
              suffix: '회',
              validator: _validateCount,
            ),
            const SizedBox(width: 8),
            _numberField(
              controller: _sets,
              label: '세트',
              suffix: '세트',
              validator: _validateCount,
              last: true,
            ),
          ],
        ),
      ],
    );
  }
}

/// 식단 추가 바텀시트. 저장하면 [MealRecord]를 돌려준다.
class MealSheet extends StatefulWidget {
  const MealSheet({super.key});

  static Future<MealRecord?> show(BuildContext context) {
    return showModalBottomSheet<MealRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const MealSheet(),
    );
  }

  @override
  State<MealSheet> createState() => _MealSheetState();
}

class _MealSheetState extends State<MealSheet> {
  final _formKey = GlobalKey<FormState>();
  final _content = TextEditingController();
  DateTime _date = today();
  MealType _type = MealType.breakfast;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(
      context,
    ).pop(MealRecord(date: _date, type: _type, content: _content.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: '식단 기록',
      formKey: _formKey,
      onSave: _save,
      children: [
        const FieldLabel('날짜'),
        DateStepper(
          date: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        const SizedBox(height: 20),
        const FieldLabel('끼니'),
        SegmentedButton<MealType>(
          showSelectedIcon: false,
          segments: [
            for (final type in MealType.values)
              ButtonSegment(value: type, label: Text(type.label)),
          ],
          selected: {_type},
          onSelectionChanged: (selection) =>
              setState(() => _type = selection.first),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _content,
          autofocus: true,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: '내용',
            hintText: '예: 닭가슴살 150g, 현미밥 반 공기',
            alignLabelWithHint: true,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? '내용을 입력하세요' : null,
        ),
      ],
    );
  }
}
