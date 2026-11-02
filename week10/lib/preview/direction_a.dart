// 방향 A "랙": 덤벨 랙에 줄지어 선 무게 숫자에서 가져온 방향.
// 비교용 시안이며 실제 앱 화면에는 아직 연결하지 않았다.
import 'package:flutter/material.dart';

import '../models/meal_record.dart';
import '../models/member.dart';
import '../models/workout_record.dart';
import '../utils/date_utils.dart';

const _bg = Color(0xFF17181A);
const _line = Color(0xFF303236);
const _text = Color(0xFFF3F3F0);
const _sub = Color(0xFFA3A6AA);

// 원판 색(IWF 규격: 25kg 빨강, 20kg 파랑, 15kg 노랑, 10kg 초록)을 목표 구분에 쓴다.
const _plate = {
  Goal.lose: Color(0xFFD8352A),
  Goal.gain: Color(0xFF2D6BD6),
  Goal.maintain: Color(0xFFF2C230),
  Goal.stamina: Color(0xFF2E9E5B),
};

TextStyle _ko(double size, FontWeight weight, [Color color = _text]) =>
    TextStyle(
      fontFamily: 'GothicA1',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.3,
    );

TextStyle _num(double size, [Color color = _text]) => TextStyle(
  fontFamily: 'BarlowCondensed',
  fontSize: size,
  fontWeight: FontWeight.w700,
  color: color,
  height: 1,
);

class DirectionA extends StatefulWidget {
  const DirectionA({super.key, required this.member, this.initialTab = 0});

  final Member member;
  final int initialTab;

  @override
  State<DirectionA> createState() => _DirectionAState();
}

class _DirectionAState extends State<DirectionA> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    final plate = _plate[m.goal]!;
    final onPlate = m.goal == Goal.maintain ? _bg : Colors.white;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.arrow_back, color: _text),
                  ),
                  Text('회원 상세', style: _ko(15, FontWeight.w500, _sub)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: plate,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      m.initial,
                      style: _ko(26, FontWeight.w900, onPlate),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _ko(
                            27,
                            FontWeight.w900,
                          ).copyWith(height: 1.15),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('목표 ', style: _ko(14, FontWeight.w500, _sub)),
                            Text(m.goal.label, style: _ko(14, FontWeight.w800)),
                            const SizedBox(width: 16),
                            Text(
                              '운동 기록 ',
                              style: _ko(14, FontWeight.w500, _sub),
                            ),
                            Text('${m.workouts.length}', style: _num(22)),
                            Text('건', style: _ko(14, FontWeight.w500, _sub)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (m.memo.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Text(
                  m.memo,
                  style: _ko(14, FontWeight.w400, _sub).copyWith(height: 1.6),
                ),
              ),
            const SizedBox(height: 22),
            _Tabs(index: _tab, onChanged: (i) => setState(() => _tab = i)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Material(
                color: _text,
                borderRadius: BorderRadius.circular(4),
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add, color: _bg, size: 20),
                        const SizedBox(width: 6),
                        Text(
                          _tab == 0 ? '운동 기록 추가' : '식단 추가',
                          style: _ko(15, FontWeight.w800, _bg),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_tab == 0)
              for (final g in groupByDate(m.workouts, (w) => w.date))
                _Group(
                  date: g.key,
                  count: '${g.value.length}종목',
                  rows: [for (final w in g.value) _WorkoutRow(w)],
                )
            else
              for (final g in groupByDate(m.meals, (x) => x.date))
                _Group(
                  date: g.key,
                  count: '${g.value.length}끼',
                  rows: [
                    for (final x in [
                      ...g.value,
                    ]..sort((a, b) => a.type.index.compareTo(b.type.index)))
                      _MealRow(x),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(int i, String label) {
      final on = i == index;
      return Expanded(
        child: InkWell(
          onTap: () => onChanged(i),
          child: Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: on ? _text : _line,
                  width: on ? 3 : 1,
                ),
              ),
            ),
            child: Text(
              label,
              style: _ko(
                15,
                on ? FontWeight.w800 : FontWeight.w500,
                on ? _text : _sub,
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [tab(0, '운동 기록'), tab(1, '식단')],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.date, required this.count, required this.rows});

  final DateTime date;
  final String count;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, today());
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(formatDate(date), style: _ko(15, FontWeight.w800)),
              if (isToday) ...[
                const SizedBox(width: 8),
                Text('오늘', style: _ko(15, FontWeight.w500, _sub)),
              ],
              const Spacer(),
              Text(count, style: _ko(13, FontWeight.w500, _sub)),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 2, color: _text),
          for (final row in rows)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _line)),
              ),
              child: row,
            ),
        ],
      ),
    );
  }
}

/// 숫자가 먼저 오는 줄: 랙에서 무게를 읽듯 왼쪽 숫자 열을 훑는다.
class _WorkoutRow extends StatelessWidget {
  const _WorkoutRow(this.record);

  final WorkoutRecord record;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 94,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: record.weightLabel, style: _num(34)),
                  TextSpan(text: ' kg', style: _num(15, _sub)),
                ],
              ),
            ),
          ),
          Expanded(
            child: Text(
              record.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _ko(16, FontWeight.w500),
            ),
          ),
          const SizedBox(width: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${record.reps}', style: _num(22)),
                TextSpan(text: '회', style: _ko(12, FontWeight.w500, _sub)),
                TextSpan(text: '  ×  ', style: _num(15, _sub)),
                TextSpan(text: '${record.sets}', style: _num(22)),
                TextSpan(text: '세트', style: _ko(12, FontWeight.w500, _sub)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow(this.record);

  final MealRecord record;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 94,
            child: Text(record.type.label, style: _ko(16, FontWeight.w900)),
          ),
          Expanded(
            child: Text(
              record.content,
              style: _ko(15, FontWeight.w400).copyWith(height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}
