const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

/// 시간을 뗀 오늘 날짜.
DateTime today() => dateOnly(DateTime.now());

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "12월 7일 (월)". 올해가 아니면 앞에 연도를 붙인다.
String formatDate(DateTime d) {
  final base = '${d.month}월 ${d.day}일 (${_weekdays[d.weekday - 1]})';
  return d.year == DateTime.now().year ? base : '${d.year}년 $base';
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
