// ============================================================
// DATABASE HELPER — SQLite setup using sqflite
// Manages DB creation, version upgrades, and table schemas
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // ── Singleton Pattern ─────────────────────────────────────
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  // ── DB Config ─────────────────────────────────────────────
  static const String _dbName = 'expense_tracker.db';
  static const int _dbVersion = 1;

  // ── Table Names ───────────────────────────────────────────
  static const String tableUsers = 'users';
  static const String tableTransactions = 'transactions';

  // ── Column Names: Users ───────────────────────────────────
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colEmail = 'email';
  static const String colPassword = 'password';
  static const String colCreatedAt = 'created_at';

  // ── Column Names: Transactions ────────────────────────────
  static const String colUserId = 'user_id';
  static const String colAmount = 'amount';
  static const String colType = 'type';           // 'income' or 'expense'
  static const String colCategory = 'category';
  static const String colDescription = 'description';
  static const String colNote = 'note';
  static const String colDate = 'date';
  static const String colUpdatedAt = 'updated_at';

  Database? _database;

  // ── Get Database Instance ─────────────────────────────────
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // ── Initialize Database ───────────────────────────────────
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTables,
    );
  }

  // ── Create Tables ─────────────────────────────────────────
  Future<void> _createTables(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE $tableUsers (
        $colId TEXT PRIMARY KEY,
        $colName TEXT NOT NULL,
        $colEmail TEXT NOT NULL UNIQUE,
        $colPassword TEXT NOT NULL,
        $colCreatedAt TEXT NOT NULL
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE $tableTransactions (
        $colId TEXT PRIMARY KEY,
        $colUserId TEXT NOT NULL,
        $colAmount REAL NOT NULL,
        $colType TEXT NOT NULL,
        $colCategory TEXT NOT NULL,
        $colDescription TEXT NOT NULL,
        $colNote TEXT,
        $colDate TEXT NOT NULL,
        $colCreatedAt TEXT NOT NULL,
        $colUpdatedAt TEXT NOT NULL,
        FOREIGN KEY ($colUserId) REFERENCES $tableUsers($colId)
      )
    ''');
  }

  // ── Close Database ────────────────────────────────────────
  Future<void> closeDatabase() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
