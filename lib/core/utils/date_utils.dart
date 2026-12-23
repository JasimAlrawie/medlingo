String toLocalDateKey(DateTime dt) {
  final local = dt.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

int calendarDaysBetween(String fromKey, String toKey) {
  final aDt = parseDateKey(fromKey);
  final bDt = parseDateKey(toKey);
  final a = DateTime.utc(aDt.year, aDt.month, aDt.day);
  final b = DateTime.utc(bDt.year, bDt.month, bDt.day);
  return b.difference(a).inDays;
}
