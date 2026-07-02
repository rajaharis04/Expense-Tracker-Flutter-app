// ============================================================
// TRANSACTION PROVIDER — Manages all transaction state
// Wraps TransactionService and exposes reactive data
// ============================================================

import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _service = TransactionService();

  // ── State ─────────────────────────────────────────────────
  List<TransactionModel> _transactions = [];
  List<TransactionModel> _filteredTransactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ── Filter state ──────────────────────────────────────────
  String _searchQuery = '';
  String _filterType = '';          // '' = all, 'income', 'expense'
  String _filterCategory = '';      // '' = all

  // ── Getters ───────────────────────────────────────────────
  List<TransactionModel> get transactions => _transactions;
  List<TransactionModel> get filteredTransactions => _filteredTransactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get filterType => _filterType;
  String get filterCategory => _filterCategory;
  bool get hasActiveFilter =>
      _filterType.isNotEmpty || _filterCategory.isNotEmpty;

  // ── Summary getters ───────────────────────────────────────
  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get netBalance => totalIncome - totalExpense;

  // ── This month's transactions ─────────────────────────────
  List<TransactionModel> get thisMonthTransactions {
    final now = DateTime.now();
    return _transactions
        .where(
          (t) => t.date.year == now.year && t.date.month == now.month,
        )
        .toList();
  }

  double get thisMonthIncome => thisMonthTransactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get thisMonthExpense => thisMonthTransactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  // ── Load all transactions for user ────────────────────────
  Future<void> loadTransactions(String userId) async {
    _setLoading(true);

    try {
      _transactions = await _service.getAllTransactions(userId);
      _applyFilters();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // ── Add transaction ───────────────────────────────────────
  Future<bool> addTransaction({
    required String userId,
    required double amount,
    required String type,
    required String category,
    required String description,
    String? note,
    required DateTime date,
  }) async {
    _setLoading(true);

    try {
      final transaction = await _service.addTransaction(
        userId: userId,
        amount: amount,
        type: type,
        category: category,
        description: description,
        note: note,
        date: date,
      );

      _transactions.insert(0, transaction);
      _sortTransactions();
      _applyFilters();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Update transaction ────────────────────────────────────
  Future<bool> updateTransaction(TransactionModel transaction) async {
    _setLoading(true);

    try {
      final updated = await _service.updateTransaction(transaction);
      final index = _transactions.indexWhere((t) => t.id == updated.id);

      if (index != -1) {
        _transactions[index] = updated;
      }

      _sortTransactions();
      _applyFilters();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Delete transaction ────────────────────────────────────
  Future<bool> deleteTransaction(String transactionId) async {
    try {
      await _service.deleteTransaction(transactionId);
      _transactions.removeWhere((t) => t.id == transactionId);
      _applyFilters();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ── Search ────────────────────────────────────────────────
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  // ── Set type filter ───────────────────────────────────────
  void setTypeFilter(String type) {
    _filterType = type;
    _applyFilters();
  }

  // ── Set category filter ───────────────────────────────────
  void setCategoryFilter(String category) {
    _filterCategory = category;
    _applyFilters();
  }

  // ── Clear all filters ─────────────────────────────────────
  void clearFilters() {
    _searchQuery = '';
    _filterType = '';
    _filterCategory = '';
    _applyFilters();
  }

  // ── Get transactions by month (for summary) ───────────────
  Future<List<Map<String, dynamic>>> getMonthlySummary(String userId) async {
    return _service.getMonthlySummary(userId);
  }

  // ── Apply search + filters in memory ─────────────────────
  void _applyFilters() {
    List<TransactionModel> result = List.from(_transactions);

    // Apply search query
    if (_searchQuery.isNotEmpty) {
      final lower = _searchQuery.toLowerCase();
      result = result.where((t) {
        return t.description.toLowerCase().contains(lower) ||
            t.category.toLowerCase().contains(lower);
      }).toList();
    }

    // Apply type filter
    if (_filterType.isNotEmpty) {
      result = result.where((t) => t.type == _filterType).toList();
    }

    // Apply category filter
    if (_filterCategory.isNotEmpty) {
      result = result.where((t) => t.category == _filterCategory).toList();
    }

    _filteredTransactions = result;
    notifyListeners();
  }

  // ── Sort by date descending ────────────────────────────────
  void _sortTransactions() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
