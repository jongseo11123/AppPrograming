// 방향 B "회원카드": 헬스장 카운터의 종이 회원 카드와 출석 도장에서 가져온 방향.
// 비교용 시안이며 실제 앱 화면에는 아직 연결하지 않았다.
import 'package:flutter/material.dart';

import '../models/meal_record.dart';
import '../models/member.dart';
import '../models/workout_record.dart';
import '../utils/date_utils.dart';

const _bg = Color(0xFFF7F9FB);
const _ink = Color(0xFF16233F);
const _sub = Color(0xFF5A6478);
const _line = Color(0xFFD7DCE5);
const _stamp = Color(0xFFCF3B28);

TextStyle _serif(double size, [Color color = _ink]) => TextStyle(
  fontFamily: 'GowunBatang',
  fontSize: size,
  fontWeight: FontWeight.w700,
  color: color,
  height: 1.25,
);

TextStyle _sans(double size, FontWeight weight, [Color color = _ink]) =>
    TextStyle(
      fontFamily: 'IBMPlexSansKR',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.4,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

class DirectionB extends StatefulWidget {
  const DirectionB({super.key, required this.member, this.initialTab = 0});

  final Member member;
  final int initialTab;

  @override
  State<DirectionB> createState() => _DirectionBState();
}

class _DirectionBState extends State<DirectionB> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final m = widget.member;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 0, 0),
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.arrow_back, color: _ink),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _serif(32),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${m.goal.label}  ·  운동 기록 ${m.workouts.length}건',
                    style: _sans(15, FontWeight.w500, _sub),
                  ),
                  if (m.memo.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(m.memo, style: _sans(14, FontWeight.w400, _sub)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            _WeekStrip(member: m),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  _tabLabel(0, '운동 기록'),
                  const SizedBox(width: 24),
                  _tabLabel(1, '식단'),
                ],
              ),
            ),
            Container(
              height: 1,
              color: _line,
              margin: const EdgeInsets.symmetric(horizontal: 22),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: _ink,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: _ink),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                child: Text(
                  _tab == 0 ? '+  운동 기록 추가' : '+  식단 추가',
                  style: _sans(15, FontWeight.w600),
                ),
              ),
            ),
            if (_tab == 0)
              for (final g in groupByDate(m.workouts, (w) => w.date))
                _Group(
                  date: g.key,
                  header: const _WorkoutHeader(),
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

  Widget _tabLabel(int i, String label) {
    final on = i == _tab;
    return InkWell(
      onTap: () => setState(() => _tab = i),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: on ? _ink : Colors.transparent, width: 2),
          ),
        ),
        child: Text(label, style: _serif(18, on ? _ink : _sub)),
      ),
    );
  }
}

/// 최근 7일 출석 칸. 기록이 있는 날에는 도장이 찍힌다.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.member});

  final Member member;

  static const _days = ['월', '화', '수', '목', '금', '토', '일'];

  @override
  Widget build(BuildContext context) {
    final now = today();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 22),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: _line),
          bottom: BorderSide(color: _line),
        ),
      ),
      child: Row(
        children: [
          for (var i = 6; i >= 0; i--)
            Expanded(
              child: Builder(
                builder: (context) {
                  final day = DateTime(now.year, now.month, now.day - i);
                  final stamped = member.hasRecordOn(day);
                  final isToday = i == 0;
                  return Column(
                    children: [
                      Text(
                        _days[day.weekday - 1],
                        style: _sans(
                          12,
                          isToday ? FontWeight.w600 : FontWeight.w400,
                          isToday ? _ink : _sub,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: stamped
                            ? BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: _stamp, width: 1.8),
                              )
                            : null,
                        child: Text(
                          '${day.day}',
                          style: _sans(
                            14,
                            stamped ? FontWeight.w600 : FontWeight.w400,
                            stamped ? _stamp : _sub,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.date, required this.rows, this.header});

  final DateTime date;
  final Widget? header;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, today());
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 30, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(formatDate(date), style: _serif(17)),
              if (isToday) ...[
                const SizedBox(width: 10),
                Transform.rotate(
                  angle: -0.07,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: _stamp, width: 1.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      '오늘',
                      style: _sans(12, FontWeight.w600, _stamp),
                    ),
                  ),
                ),
              ],
              if (header != null) Expanded(child: header!),
            ],
          ),
          const SizedBox(height: 8),
          Container(height: 1.5, color: _ink),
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

const double _wKg = 58;
const double _wReps = 42;
const double _wSets = 46;

/// 표 머리: 날짜 줄 오른쪽에 붙어 아래 숫자 열의 단위를 알려 준다.
class _WorkoutHeader extends StatelessWidget {
  const _WorkoutHeader();

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, double width) => SizedBox(
      width: width,
      child: Text(
        label,
        textAlign: TextAlign.right,
        style: _sans(12, FontWeight.w400, _sub),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [cell('kg', _wKg), cell('회', _wReps), cell('세트', _wSets)],
    );
  }
}

class _WorkoutRow extends StatelessWidget {
  const _WorkoutRow(this.record);

  final WorkoutRecord record;

  @override
  Widget build(BuildContext context) {
    Widget cell(String value, double width) => SizedBox(
      width: width,
      child: Text(
        value,
        textAlign: TextAlign.right,
        style: _sans(16, FontWeight.w500),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              record.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _sans(16, FontWeight.w400),
            ),
          ),
          cell(record.weightLabel, _wKg),
          cell('${record.reps}', _wReps),
          cell('${record.sets}', _wSets),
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
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(record.type.label, style: _sans(15, FontWeight.w600)),
          ),
          Expanded(
            child: Text(
              record.content,
              style: _sans(15, FontWeight.w400).copyWith(height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}
