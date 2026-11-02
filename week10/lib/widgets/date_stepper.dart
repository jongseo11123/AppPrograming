import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/date_utils.dart';

/// ◀ 날짜 ▶ 로 하루씩 옮기는 날짜 선택기.
/// 기록은 지난 일을 적는 것이므로 오늘 이후로는 넘어가지 않는다.
class DateStepper extends StatelessWidget {
  const DateStepper({super.key, required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, today());

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: '이전 날',
            icon: const Icon(Icons.chevron_left),
            onPressed: () =>
                onChanged(DateTime(date.year, date.month, date.day - 1)),
          ),
          Expanded(
            child: Text(
              isToday ? '${formatDate(date)} · 오늘' : formatDate(date),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          IconButton(
            tooltip: '다음 날',
            icon: const Icon(Icons.chevron_right),
            onPressed: isToday
                ? null
                : () =>
                      onChanged(DateTime(date.year, date.month, date.day + 1)),
          ),
        ],
      ),
    );
  }
}

/// 입력 칸 위에 붙는 작은 이름표.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textSub,
        ),
      ),
    );
  }
}
