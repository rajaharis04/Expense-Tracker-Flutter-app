// ============================================================
// APP COLORS — Light & Professional Theme
// Inspired by soft blue/white design reference
// ============================================================

import 'package:flutter/material.dart';

class AppColors {
  // ── Private constructor (prevent instantiation) ──────────
  AppColors._();

  // ── Background Colors ────────────────────────────────────
  static const Color background = Color(0xFFF0F7FF);       // Very light sky blue
  static const Color surface = Color(0xFFFFFFFF);           // Pure white (cards)
  static const Color surfaceVariant = Color(0xFFE8F4FE);   // Soft blue-tinted white

  // ── Primary Brand Colors ─────────────────────────────────
  static const Color primary = Color(0xFF5DB8FF);           // Sky blue (main)
  static const Color primaryDark = Color(0xFF3A9FE8);       // Darker blue
  static const Color primaryLight = Color(0xFFB8DFFF);      // Very light blue
  static const Color primaryContainer = Color(0xFFD6EEFF);  // Light blue container

  // ── Text Colors ──────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A2340);       // Deep navy
  static const Color textSecondary = Color(0xFF8A96A3);     // Muted grey
  static const Color textHint = Color(0xFFBBC5CE);          // Placeholder text

  // ── Income & Expense Colors ───────────────────────────────
  static const Color income = Color(0xFF4CAF50);            // Green for income
  static const Color incomeLight = Color(0xFFE8F5E9);       // Light green bg
  static const Color expense = Color(0xFFEF5350);           // Red for expense
  static const Color expenseLight = Color(0xFFFFEBEE);      // Light red bg

  // ── Border & Divider ─────────────────────────────────────
  static const Color border = Color(0xFFE0EAF5);            // Soft blue-grey border
  static const Color divider = Color(0xFFF0F4F8);           // Very light divider

  // ── Shadow ───────────────────────────────────────────────
  static const Color shadow = Color(0x0F5DB8FF);            // Subtle blue shadow

  // ── Category Colors (for icons/chips) ────────────────────
  static const Color catFood = Color(0xFFFF8A65);
  static const Color catTransport = Color(0xFF42A5F5);
  static const Color catShopping = Color(0xFFAB47BC);
  static const Color catBills = Color(0xFFEF5350);
  static const Color catHealth = Color(0xFF26C6DA);
  static const Color catSalary = Color(0xFF66BB6A);
  static const Color catBusiness = Color(0xFF5C6BC0);
  static const Color catOthers = Color(0xFF8D8D8D);
  static const Color catEntertainment = Color(0xFFFFCA28);
  static const Color catEducation = Color(0xFF26A69A);
}
