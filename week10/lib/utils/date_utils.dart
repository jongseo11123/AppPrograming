const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

/// 시간을 뗀 오늘 날짜.
DateTime today() => dateOnly(DateTime.now());

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// 오늘에서 n일 전.
DateTime daysAgo(int n) {
  final t = today();
  return DateTime(t.year, t.month, t.day - n);
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// 오늘 / 어제 / 3일 전 / 내일 / 3일 뒤
String relativeDay(DateTime d) {
  final diff = today().difference(dateOnly(d)).inDays;
  if (diff == 0) return '오늘';
  if (diff == -1) return '내일';
  if (diff < 0) return '${-diff}일 뒤';
  if (diff == 1) return '어제';
  return '$diff일 전';
}

/// 12월 8일 월요일
String fullDay(DateTime d) =>
    '${d.month}월 ${d.day}일 ${_weekdays[d.weekday - 1]}요일';

/// 오전 9:30 / 오후 3:00
String formatTime(DateTime d) {
  final half = d.hour < 12 ? '오전' : '오후';
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$half $hour:${d.minute.toString().padLeft(2, '0')}';
}

/// 5850 → 5,850
String thousands(num n) {
  final s = n.round().toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
    out.write(s[i]);
  }
  return out.toString();
}

/// 날짜가 같은 기록끼리 묶어, 최근 날짜가 먼저 오도록 돌려준다.
List<MapEntry<DateTime, List<T>>> groupByDate<T>(
  Iterable<T> items,
  DateTime Function(T item) dateOf,
) {
  final groups = <DateTime, List<T>>{};
  for (final item in items) {
    groups.putIfAbsent(dateOnly(dateOf(item)), () => []).add(item);
  }
  return groups.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
}
