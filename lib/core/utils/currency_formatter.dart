// ============================================================
// CURRENCY FORMATTER — Format amounts with PKR/currency symbol
// ============================================================

import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static const String _currencySymbol = 'PKR';

  // ── Format amount with symbol ─────────────────────────────
  static String format(double amount) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '$_currencySymbol ${formatter.format(amount)}';
  }

  // ── Format compact (for cards) ────────────────────────────
  static String formatCompact(double amount) {
    if (amount >= 1000000) {
      return '$_currencySymbol ${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '$_currencySymbol ${(amount / 1000).toStringAsFixed(1)}K';
    }
    return format(amount);
  }

  // ── Format without symbol ─────────────────────────────────
  static String formatPlain(double amount) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return formatter.format(amount);
  }
}
