import 'package:sqlite3/sqlite3.dart';

/// Thrown when the database cannot be opened safely.
class DatabaseOpenException implements Exception {
  const DatabaseOpenException(this.reason);

  final String reason;

  @override
  String toString() => 'DatabaseOpenException: $reason';
}

/// The encrypted SQLite database and its schema migrations.
class AppDatabase {
  AppDatabase._(this.raw);

  /// Schema version this app understands. Raise it with each new migration.
  static const schemaVersion = 3;

  /// `_migrations[0]` upgrades version 0 to 1, and so on. Never edit a
  /// released migration; add a new one.
  static const List<List<String>> _migrations = [
    [
      '''
      CREATE TABLE tasks (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL CHECK (length(title) > 0),
        due_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending'
          CHECK (status IN ('pending', 'completed')),
        completed_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )
      ''',
      'CREATE INDEX tasks_status_due ON tasks (status, due_date)',
      '''
      CREATE TABLE settings (
        key TEXT NOT NULL PRIMARY KEY,
        value TEXT NOT NULL
      )
      ''',
    ],
    // 2: details for the Planner. Existing tasks keep all their data.
    [
      'ALTER TABLE tasks ADD COLUMN due_time TEXT',
      "ALTER TABLE tasks ADD COLUMN category TEXT NOT NULL DEFAULT 'personal'",
      'ALTER TABLE tasks ADD COLUMN priority INTEGER NOT NULL DEFAULT 0',
      'ALTER TABLE tasks ADD COLUMN notes TEXT',
    ],
    // 3: repeating tasks. Existing tasks do not repeat.
    [
      "ALTER TABLE tasks ADD COLUMN repeat TEXT NOT NULL DEFAULT 'none'",
      'ALTER TABLE tasks ADD COLUMN series_id TEXT',
      'ALTER TABLE tasks ADD COLUMN series_index INTEGER NOT NULL DEFAULT 0',
      'ALTER TABLE tasks ADD COLUMN series_start TEXT',
      'CREATE INDEX tasks_series ON tasks (series_id, series_index)',
    ],
  ];

  final Database raw;

  /// Opens (or creates) the encrypted database file at [path].
  /// [hexKey] must be 64 hexadecimal characters.
  static AppDatabase open(String path, {required String hexKey}) {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hexKey)) {
      throw const DatabaseOpenException('invalid key format');
    }
    final db = sqlite3.open(path);
    try {
      // Plain SQLite ignores "PRAGMA key" and would store data unencrypted,
      // so refuse to continue unless the cipher build is loaded.
      if (db.select('PRAGMA cipher').isEmpty) {
        throw const DatabaseOpenException('encryption is not available');
      }
      db.execute("PRAGMA key = '$hexKey'");
      // Fails here if the key is wrong or the file is damaged.
      db.select('SELECT count(*) FROM sqlite_master');
      migrate(db);
      return AppDatabase._(db);
    } catch (_) {
      db.close();
      rethrow;
    }
  }

  /// A throwaway database for tests.
  static AppDatabase inMemory() {
    final db = sqlite3.openInMemory();
    migrate(db);
    return AppDatabase._(db);
  }

  /// Upgrades [db] step by step. Tests pass [target] to build an old schema.
  static void migrate(Database db, {int target = schemaVersion}) {
    final current = db.userVersion;
    if (current > target) {
      throw const DatabaseOpenException('data is from a newer app version');
    }
    if (current == target) return;
    db.execute('BEGIN IMMEDIATE');
    try {
      for (var version = current; version < target; version++) {
        _migrations[version].forEach(db.execute);
      }
      db.userVersion = target;
      db.execute('COMMIT');
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }

  void close() => raw.close();
}
