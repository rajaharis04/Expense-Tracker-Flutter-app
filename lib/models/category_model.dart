// ============================================================
// CATEGORY MODEL — Expense/income categories with icon & color
// ============================================================

import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

// ── Predefined Categories ─────────────────────────────────
class AppCategories {
  AppCategories._();

  // Expense categories
  static const List<CategoryModel> expense = [
    CategoryModel(
      id: 'food',
      name: 'Food & Dining',
      icon: Icons.restaurant_rounded,
      color: AppColors.catFood,
    ),
    CategoryModel(
      id: 'transport',
      name: 'Transport',
      icon: Icons.directions_car_rounded,
      color: AppColors.catTransport,
    ),
    CategoryModel(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: AppColors.catShopping,
    ),
    CategoryModel(
      id: 'bills',
      name: 'Bills & Utilities',
      icon: Icons.receipt_long_rounded,
      color: AppColors.catBills,
    ),
    CategoryModel(
      id: 'health',
      name: 'Health',
      icon: Icons.favorite_rounded,
      color: AppColors.catHealth,
    ),
    CategoryModel(
      id: 'entertainment',
      name: 'Entertainment',
      icon: Icons.movie_rounded,
      color: AppColors.catEntertainment,
    ),
    CategoryModel(
      id: 'education',
      name: 'Education',
      icon: Icons.school_rounded,
      color: AppColors.catEducation,
    ),
    CategoryModel(
      id: 'others_expense',
      name: 'Others',
      icon: Icons.more_horiz_rounded,
      color: AppColors.catOthers,
    ),
  ];

  // Income categories
  static const List<CategoryModel> income = [
    CategoryModel(
      id: 'salary',
      name: 'Salary',
      icon: Icons.account_balance_wallet_rounded,
      color: AppColors.catSalary,
    ),
    CategoryModel(
      id: 'business',
      name: 'Business',
      icon: Icons.business_center_rounded,
      color: AppColors.catBusiness,
    ),
    CategoryModel(
      id: 'freelance',
      name: 'Freelance',
      icon: Icons.laptop_mac_rounded,
      color: AppColors.catTransport,
    ),
    CategoryModel(
      id: 'investment',
      name: 'Investment',
      icon: Icons.trending_up_rounded,
      color: AppColors.catHealth,
    ),
    CategoryModel(
      id: 'others_income',
      name: 'Others',
      icon: Icons.more_horiz_rounded,
      color: AppColors.catOthers,
    ),
  ];

  // All categories combined
  static List<CategoryModel> get all => [...expense, ...income];

  // ── Find category by ID ───────────────────────────────────
  static CategoryModel findById(String id) {
    return all.firstWhere(
      (cat) => cat.id == id,
      orElse: () => const CategoryModel(
        id: 'others_expense',
        name: 'Others',
        icon: Icons.more_horiz_rounded,
        color: AppColors.catOthers,
      ),
    );
  }
}
