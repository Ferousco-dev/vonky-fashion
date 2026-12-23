const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "Today 14:05", "Yesterday 09:30", "12 Dec", "12 Dec 2025".
String when(DateTime time, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final clock = '${_two(time.hour)}:${_two(time.minute)}';
  final days = DateTime(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime(time.year, time.month, time.day)).inDays;
  if (days == 0) return 'Today $clock';
  if (days == 1) return 'Yesterday $clock';
  final date = '${time.day} ${_months[time.month - 1]}';
  return time.year == today.year ? date : '$date ${time.year}';
}
