// 방향 C "정석": 국내 서비스 앱의 표준 문법에 형광 테이프 한 줄을 더한 방향.
// 비교용 시안이며 실제 앱 화면에는 아직 연결하지 않았다.
import 'package:flutter/material.dart';

import '../models/meal_record.dart';
import '../models/member.dart';
import '../models/workout_record.dart';
import '../utils/date_utils.dart';

const _ground = Color(0xFFF1F2F4);
const _white = Colors.white;
const _text = Color(0xFF111315);
const _sub = Color(0xFF666D78);
const _line = Color(0xFFECEEF1);
// 바닥 구획 테이프·케틀벨 손잡이의 형광 라임. 글자색이 아니라 면으로만 쓴다.
const _tape = Color(0xFFC9F53D);

TextStyle _t(double size, FontWeight weight, [Color color = _text]) =>
    TextStyle(
      fontFamily: 'SUIT',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.35,
      letterSpacing: -0.2,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// 형광 테이프를 글자 아래 절반에 깐다.
class _Taped extends StatelessWidget {
  const _Taped(this.text, this.style);

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: -3,
          right: -3,
          bottom: 1,
          height: (style.fontSize ?? 14) * 0.52,
          child: const ColoredBox(color: _tape),
        ),
        Text(text, style: style),
      ],
    );
  }
}

class DirectionC extends StatefulWidget {
  const DirectionC({super.key, required this.member, this.initialTab = 0});

  final Member member;
  final int initialTab;

  @override
  State<DirectionC> createState() => _DirectionCState();
}

class _DirectionCState extends State<DirectionC> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final m = widget.member;

    return Scaffold(
      backgroundColor: _ground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            ColoredBox(
              color: _white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 0, 0),
                      child: IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 20,
                          color: _text,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _t(
                            28,
                            FontWeight.w800,
                          ).copyWith(letterSpacing: -0.6, height: 1.2),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _Taped(m.goal.label, _t(15, FontWeight.w700)),
                            const SizedBox(width: 12),
                            Text(
                              '운동 기록 ${m.workouts.length}건',
                              style: _t(15, FontWeight.w500, _sub),
                            ),
                          ],
                        ),
                        if (m.memo.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            m.memo,
                            style: _t(
                              14,
                              FontWeight.w500,
                              _sub,
                            ).copyWith(height: 1.55),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(children: [_tabItem(0, '운동 기록'), _tabItem(1, '식단')]),
                ],
              ),
            ),
            Container(
              color: _white,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(20),
              child: FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: _text,
                  foregroundColor: _white,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  _tab == 0 ? '운동 기록 추가' : '식단 추가',
                  style: _t(16, FontWeight.w700, _white),
                ),
              ),
            ),
            if (_tab == 0)
              for (final g in groupByDate(m.workouts, (w) => w.date))
                _Group(
                  date: g.key,
                  rows: [for (final w in g.value) _WorkoutRow(w)],
                )
            else
              for (final g in groupByDate(m.meals, (x) => x.date))
                _Group(
                  date: g.key,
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

  Widget _tabItem(int i, String label) {
    final on = i == _tab;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = i),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: on ? _text : _line, width: 2),
            ),
          ),
          child: Text(
            label,
            style: _t(
              16,
              on ? FontWeight.w700 : FontWeight.w500,
              on ? _text : _sub,
            ),
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.date, required this.rows});

  final DateTime date;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, today());
    final style = _t(18, FontWeight.w800).copyWith(letterSpacing: -0.4);
    return Container(
      color: _white,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (isToday) ...[
                _Taped('오늘', style),
                const SizedBox(width: 10),
                Text(formatDate(date), style: _t(15, FontWeight.w500, _sub)),
              ] else
                Text(formatDate(date), style: style),
            ],
          ),
          const SizedBox(height: 8),
          for (final (i, row) in rows.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: i == 0
                      ? BorderSide.none
                      : const BorderSide(color: _line),
                ),
              ),
              child: row,
            ),
        ],
      ),
    );
  }
}

class _WorkoutRow extends StatelessWidget {
  const _WorkoutRow(this.record);

  final WorkoutRecord record;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              record.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _t(16, FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${record.weightLabel}kg', style: _t(17, FontWeight.w800)),
              const SizedBox(height: 1),
              Text(
                '${record.reps}회 × ${record.sets}세트',
                style: _t(13, FontWeight.w500, _sub),
              ),
            ],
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
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            child: Text(record.type.label, style: _t(15, FontWeight.w700)),
          ),
          Expanded(
            child: Text(
              record.content,
              style: _t(15, FontWeight.w500).copyWith(height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}
