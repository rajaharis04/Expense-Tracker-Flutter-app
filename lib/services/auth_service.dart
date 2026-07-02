// ============================================================
// AUTH SERVICE — Handles user registration and login via SQLite
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../core/database/database_helper.dart';
import '../models/user_model.dart';

class AuthService {
  final _db = DatabaseHelper.instance;
  final _uuid = const Uuid();

  // ── Register a new user ───────────────────────────────────
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await _db.database;

    // Check if email already exists
    final existing = await db.query(
      DatabaseHelper.tableUsers,
      where: '${DatabaseHelper.colEmail} = ?',
      whereArgs: [email.toLowerCase()],
    );

    if (existing.isNotEmpty) {
      throw Exception('An account with this email already exists');
    }

    // Create new user
    final user = UserModel(
      id: _uuid.v4(),
      name: name.trim(),
      email: email.toLowerCase().trim(),
      password: password,
      createdAt: DateTime.now(),
    );

    await db.insert(
      DatabaseHelper.tableUsers,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );

    return user;
  }

  // ── Login with email and password ─────────────────────────
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final db = await _db.database;

    final result = await db.query(
      DatabaseHelper.tableUsers,
      where:
          '${DatabaseHelper.colEmail} = ? AND ${DatabaseHelper.colPassword} = ?',
      whereArgs: [email.toLowerCase().trim(), password],
    );

    if (result.isEmpty) {
      throw Exception('Invalid email or password');
    }

    return UserModel.fromMap(result.first);
  }

  // ── Get user by ID ────────────────────────────────────────
  Future<UserModel?> getUserById(String id) async {
    final db = await _db.database;

    final result = await db.query(
      DatabaseHelper.tableUsers,
      where: '${DatabaseHelper.colId} = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }
}
