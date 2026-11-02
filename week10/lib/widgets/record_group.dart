import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/date_utils.dart';

/// 같은 날짜의 기록을 운동일지 한 쪽처럼 묶어 보여 준다.
/// 날짜가 제목이고, 그 아래 카드 안에 기록이 한 줄씩 괘선으로 나뉜다.
class RecordGroup extends StatelessWidget {
  const RecordGroup({super.key, required this.date, required this.rows});

  final DateTime date;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, today());

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              isToday ? '${formatDate(date)} · 오늘' : formatDate(date),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textSub,
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const Divider(indent: 16, endIndent: 16),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 옆으로 밀면 삭제되는 기록 한 줄.
class SwipeToDelete extends StatelessWidget {
  const SwipeToDelete({super.key, required this.onDelete, required this.child});

  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;

    Widget background(Alignment alignment) {
      return Container(
        color: error,
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, color: Colors.white, size: 20),
            SizedBox(width: 6),
            Text(
              '삭제',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Dismissible(
      // key는 부모에서 넘겨받은 것을 그대로 쓴다.
      key: key!,
      background: background(Alignment.centerLeft),
      secondaryBackground: background(Alignment.centerRight),
      onDismissed: (_) => onDelete(),
      child: ColoredBox(color: AppColors.surface, child: child),
    );
  }
}
