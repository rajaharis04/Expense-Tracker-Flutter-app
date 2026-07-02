// ============================================================
// TRANSACTION SERVICE — CRUD operations on transactions table
// ============================================================

import 'package:uuid/uuid.dart';
import '../core/database/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionService {
  final _db = DatabaseHelper.instance;
  final _uuid = const Uuid();

  // ── Add a new transaction ─────────────────────────────────
  Future<TransactionModel> addTransaction({
    required String userId,
    required double amount,
    required String type,
    required String category,
    required String description,
    String? note,
    required DateTime date,
  }) async {
    final db = await _db.database;
    final now = DateTime.now();

    final transaction = TransactionModel(
      id: _uuid.v4(),
      userId: userId,
      amount: amount,
      type: type,
      category: category,
      description: description.trim(),
      note: note?.trim(),
      date: date,
      createdAt: now,
      updatedAt: now,
    );

    await db.insert(DatabaseHelper.tableTransactions, transaction.toMap());
    return transaction;
  }

  // ── Update an existing transaction ────────────────────────
  Future<TransactionModel> updateTransaction(
    TransactionModel transaction,
  ) async {
    final db = await _db.database;
    final updated = transaction.copyWith(updatedAt: DateTime.now());

    await db.update(
      DatabaseHelper.tableTransactions,
      updated.toMap(),
      where: '${DatabaseHelper.colId} = ?',
      whereArgs: [transaction.id],
    );

    return updated;
  }

  // ── Delete a transaction ──────────────────────────────────
  Future<void> deleteTransaction(String transactionId) async {
    final db = await _db.database;

    await db.delete(
      DatabaseHelper.tableTransactions,
      where: '${DatabaseHelper.colId} = ?',
      whereArgs: [transactionId],
    );
  }

  // ── Get all transactions for a user ───────────────────────
  Future<List<TransactionModel>> getAllTransactions(String userId) async {
    final db = await _db.database;

    final result = await db.query(
      DatabaseHelper.tableTransactions,
      where: '${DatabaseHelper.colUserId} = ?',
      whereArgs: [userId],
      orderBy: '${DatabaseHelper.colDate} DESC',
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // ── Get transactions for a specific month ─────────────────
  Future<List<TransactionModel>> getTransactionsByMonth(
    String userId,
    int year,
    int month,
  ) async {
    final db = await _db.database;

    // Build date range for the month
    final startDate =
        DateTime(year, month, 1).toIso8601String();
    final endDate =
        DateTime(year, month + 1, 0, 23, 59, 59).toIso8601String();

    final result = await db.query(
      DatabaseHelper.tableTransactions,
      where:
          '${DatabaseHelper.colUserId} = ? AND ${DatabaseHelper.colDate} >= ? AND ${DatabaseHelper.colDate} <= ?',
      whereArgs: [userId, startDate, endDate],
      orderBy: '${DatabaseHelper.colDate} DESC',
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // ── Search transactions ───────────────────────────────────
  Future<List<TransactionModel>> searchTransactions(
    String userId,
    String query,
  ) async {
    final db = await _db.database;
    final lowerQuery = '%${query.toLowerCase()}%';

    final result = await db.query(
      DatabaseHelper.tableTransactions,
      where:
          '${DatabaseHelper.colUserId} = ? AND (LOWER(${DatabaseHelper.colDescription}) LIKE ? OR LOWER(${DatabaseHelper.colCategory}) LIKE ?)',
      whereArgs: [userId, lowerQuery, lowerQuery],
      orderBy: '${DatabaseHelper.colDate} DESC',
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // ── Filter transactions by type and/or category ───────────
  Future<List<TransactionModel>> filterTransactions(
    String userId, {
    String? type,
    String? category,
  }) async {
    final db = await _db.database;

    String where = '${DatabaseHelper.colUserId} = ?';
    final List<dynamic> whereArgs = [userId];

    if (type != null && type.isNotEmpty) {
      where += ' AND ${DatabaseHelper.colType} = ?';
      whereArgs.add(type);
    }

    if (category != null && category.isNotEmpty) {
      where += ' AND ${DatabaseHelper.colCategory} = ?';
      whereArgs.add(category);
    }

    final result = await db.query(
      DatabaseHelper.tableTransactions,
      where: where,
      whereArgs: whereArgs,
      orderBy: '${DatabaseHelper.colDate} DESC',
    );

    return result.map(TransactionModel.fromMap).toList();
  }

  // ── Get monthly summary (total income & expense per month) ─
  Future<List<Map<String, dynamic>>> getMonthlySummary(String userId) async {
    final db = await _db.database;

    final result = await db.rawQuery(
      '''
      SELECT 
        strftime('%Y-%m', date) as month,
        SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END) as total_income,
        SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END) as total_expense
      FROM ${DatabaseHelper.tableTransactions}
      WHERE ${DatabaseHelper.colUserId} = ?
      GROUP BY strftime('%Y-%m', date)
      ORDER BY month DESC
      LIMIT 12
      ''',
      [userId],
    );

    return result;
  }
}
