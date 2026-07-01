import 'dart:math';

String generateId() {
  final rand = Random();
  final now = DateTime.now().millisecondsSinceEpoch;
  return '$now-${rand.nextInt(1000000)}';
}

double parseDouble(String? raw) {
  if (raw == null) return 0;
  final v = double.tryParse(raw.trim());
  return v ?? 0;
}

int parseIntSafe(String? raw) {
  if (raw == null) return 0;
  final v = int.tryParse(raw.trim());
  return v ?? 0;
}

String formatShortDate(DateTime date) {
  final month = _monthShort(date.month);
  return '${date.day} $month ${date.year}';
}

String _monthShort(int month) {
  const months = [
    'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
  ];
  if (month < 1 || month > 12) return 'Unknown';
  return months[month - 1];
}
