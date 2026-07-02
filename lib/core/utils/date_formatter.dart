// ============================================================
// DATE FORMATTER — Format dates in various display styles
// ============================================================

import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  // ── Standard date display: July 1, 2026 ──────────────────
  static String formatFull(DateTime date) {
    return DateFormat('MMMM d, yyyy').format(date);
  }

  // ── Short date: Jul 1, 2026 ───────────────────────────────
  static String formatShort(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  // ── Month & Year only: July 2026 ─────────────────────────
  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  // ── Short Month & Year: Jul 2026 ─────────────────────────
  static String formatShortMonthYear(DateTime date) {
    return DateFormat('MMM yyyy').format(date);
  }

  // ── Day & Time: Mon, Jul 1 ────────────────────────────────
  static String formatDayDate(DateTime date) {
    return DateFormat('EEE, MMM d').format(date);
  }

  // ── ISO format for storing in DB: 2026-07-01 ─────────────
  static String toStorage(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // ── Parse ISO string from DB ──────────────────────────────
  static DateTime fromStorage(String dateString) {
    return DateTime.parse(dateString);
  }

  // ── Relative label: Today / Yesterday / date ─────────────
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final inputDate = DateTime(date.year, date.month, date.day);
    final diff = today.difference(inputDate).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '${diff}d ago';
    return formatShort(date);
  }
}
