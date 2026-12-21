/// Helper for Arabic month/day formatting without relying on `initializeDateFormatting`.
class ArabicDateHelper {
  const ArabicDateHelper._();

  static const List<String> _months = [
    '',
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Indexed by `DateTime.weekday` (1 = Monday .. 7 = Sunday).
  static const List<String> _weekdaysFull = [
    '',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  /// Short day labels for the 4-column leave grid.
  static const List<String> _weekdaysShort = [
    '',
    'اثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
    'أحد',
  ];

  static String monthName(int month) {
    if (month < 1 || month > 12) return '';
    return _months[month];
  }

  static String weekdayFull(int weekday) {
    if (weekday < 1 || weekday > 7) return '';
    return _weekdaysFull[weekday];
  }

  static String weekdayShort(int weekday) {
    if (weekday < 1 || weekday > 7) return '';
    return _weekdaysShort[weekday];
  }

  /// e.g. `28 نوفمبر`
  static String formatDayMonth(DateTime date) {
    return '${date.day} ${monthName(date.month)}';
  }

  /// e.g. `السبت 28 نوفمبر`
  static String formatWeekdayDayMonth(DateTime date) {
    return '${weekdayFull(date.weekday)} ${date.day} ${monthName(date.month)}';
  }

  /// e.g. `28 نوفمبر 2026`
  static String formatFullDate(DateTime date) {
    return '${date.day} ${monthName(date.month)} ${date.year}';
  }

  /// e.g. `السبت 28 نوفمبر 2026`
  static String formatWeekdayFullDate(DateTime date) {
    return '${weekdayFull(date.weekday)} ${date.day} ${monthName(date.month)} ${date.year}';
  }

  /// Formats currency amount in EGP with thousands separators: `1,500 ج.م`
  static String formatCurrency(num amount) {
    final isWhole = amount == amount.roundToDouble();
    final formatted = isWhole
        ? _addThousandsSeparator(amount.round().toString())
        : _formatDecimal(amount);
    return '$formatted ج.م';
  }

  static String _formatDecimal(num value) {
    final parts = value.toStringAsFixed(2).split('.');
    final intPart = _addThousandsSeparator(parts[0]);
    final fracPart = parts[1].replaceAll(RegExp(r'0+$'), '');
    return fracPart.isEmpty ? intPart : '$intPart.$fracPart';
  }

  static String _addThousandsSeparator(String digits) {
    final isNeg = digits.startsWith('-');
    final raw = isNeg ? digits.substring(1) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final posFromEnd = raw.length - i;
      buffer.write(raw[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return isNeg ? '-${buffer.toString()}' : buffer.toString();
  }

  /// Extracts first name from full name.
  static String firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'زميل';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// Extracts up to 2 initials from Arabic or English full name.
  static String initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'م';
    if (parts.length == 1) {
      return parts.first.characters.first;
    }
    return '${parts[0].characters.first}${parts[1].characters.first}';
  }

  /// Formats timestamp into readable Arabic date + time.
  static String formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour;
    final m = local.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'م' : 'ص';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '${formatFullDate(local)} • $h12:$m $period';
  }
}

extension _StringCharactersFallback on String {
  Iterable<String> get characters => runes.map(String.fromCharCode);
}
