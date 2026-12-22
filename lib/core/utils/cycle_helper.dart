import '../constants/app_constants.dart';
import 'arabic_date_helper.dart';

class CycleHelper {
  const CycleHelper._();

  /// Computes the `cycle_key` (`YYYY-MM`) for a given date.
  /// Matches Postgres `public.compute_cycle_key(p_date date)` exactly:
  /// Days 26..31 belong to the next month's cycle.
  static String getCycleKeyForDate(DateTime date) {
    int y = date.year;
    int m = date.month;
    if (date.day >= AppConstants.cycleStartDay) {
      m += 1;
      if (m > 12) {
        m = 1;
        y += 1;
      }
    }
    return '$y-${m.toString().padLeft(2, '0')}';
  }

  /// Current active cycle key based on local date.
  static String getCurrentCycleKey([DateTime? now]) {
    final target = now ?? DateTime.now();
    return getCycleKeyForDate(target);
  }

  /// Default booking cycle key (next cycle) when opening the app.
  static String getDefaultBookingCycleKey([DateTime? now]) {
    return shiftCycleKey(getCycleKeyForDate(now ?? DateTime.now()), 1);
  }

  /// Parses `YYYY-MM` into `(year, month)`.
  static ({int year, int month}) parseCycleKey(String cycleKey) {
    final parts = cycleKey.split('-');
    if (parts.length != 2) {
      throw FormatException('Invalid cycle key: $cycleKey');
    }
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    return (year: year, month: month);
  }

  /// Shifts a `cycle_key` by [deltaMonths] (e.g. -1 for previous, +1 for next).
  static String shiftCycleKey(String cycleKey, int deltaMonths) {
    final parsed = parseCycleKey(cycleKey);
    final shifted = DateTime(parsed.year, parsed.month + deltaMonths, 1);
    return '${shifted.year}-${shifted.month.toString().padLeft(2, '0')}';
  }

  /// Start date (inclusive) of the cycle: 26th of previous month.
  static DateTime getCycleStartDate(String cycleKey) {
    final parsed = parseCycleKey(cycleKey);
    final prevMonth = DateTime(parsed.year, parsed.month - 1, 1);
    return DateTime(prevMonth.year, prevMonth.month, AppConstants.cycleStartDay);
  }

  /// End date (inclusive) of the cycle: 25th of cycle month.
  static DateTime getCycleEndDate(String cycleKey) {
    final parsed = parseCycleKey(cycleKey);
    return DateTime(parsed.year, parsed.month, AppConstants.cycleEndDay);
  }

  /// Returns ALL dates in the cycle (26th prev month → 25th cycle month).
  static List<DateTime> getCycleDays(String cycleKey) {
    final start = getCycleStartDate(cycleKey);
    final end = getCycleEndDate(cycleKey);
    final days = <DateTime>[];
    var cursor = start;
    while (!cursor.isAfter(end)) {
      days.add(DateTime(cursor.year, cursor.month, cursor.day));
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return days;
  }

  /// Formats a DateTime to `YYYY-MM-DD` for Postgres `date` column.
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses `YYYY-MM-DD` string into a local date-only DateTime.
  static DateTime parseIsoDate(String value) {
    final datePart = value.split('T').first.split(' ').first;
    final parts = datePart.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Returns true if two DateTimes refer to the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Thursday and Friday allow only 1 employee per shift.
  static bool isThuOrFri(DateTime date) =>
      date.weekday == DateTime.thursday || date.weekday == DateTime.friday;

  /// Effective maximum leaves per shift for the given [date].
  /// Thursday/Friday are capped at 1; other days use [shiftMaxPerDay].
  static int maxLeavesForDate(DateTime date, int shiftMaxPerDay) {
    return isThuOrFri(date) ? 1 : shiftMaxPerDay;
  }

  /// e.g. `26 نوفمبر ← 25 ديسمبر 2026` or across years: `26 ديسمبر 2026 ← 25 يناير 2027`
  static String formatCycleRange(String cycleKey) {
    final start = getCycleStartDate(cycleKey);
    final end = getCycleEndDate(cycleKey);
    final startMonth = ArabicDateHelper.monthName(start.month);
    final endMonth = ArabicDateHelper.monthName(end.month);
    if (start.year == end.year) {
      return '${start.day} $startMonth ← ${end.day} $endMonth ${end.year}';
    }
    return '${start.day} $startMonth ${start.year} ← ${end.day} $endMonth ${end.year}';
  }

  /// e.g. `ديسمبر 2026`
  static String formatCycleTitle(String cycleKey) {
    final parsed = parseCycleKey(cycleKey);
    return '${ArabicDateHelper.monthName(parsed.month)} ${parsed.year}';
  }
}
