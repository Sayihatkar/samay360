import 'app_database.dart';

class SettingsRepository {
  SettingsRepository(this._database);

  final AppDatabase _database;

  String? read(String key) {
    final rows = _database.raw.select(
      'SELECT value FROM settings WHERE key = ?',
      [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  /// A null [value] removes the setting.
  void write(String key, String? value) {
    if (value == null) {
      _database.raw.execute('DELETE FROM settings WHERE key = ?', [key]);
      return;
    }
    _database.raw.execute(
      'INSERT INTO settings (key, value) VALUES (?, ?) '
      'ON CONFLICT (key) DO UPDATE SET value = excluded.value',
      [key, value],
    );
  }
}
