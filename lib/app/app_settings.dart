import 'package:material_ui/material_ui.dart';

import '../data/database/settings_repository.dart';

/// Theme and language choices, saved in the database.
class AppSettings extends ChangeNotifier {
  AppSettings(this._repository)
    : _themeMode = _readTheme(_repository.read(_themeKey)),
      _languageCode = _readLanguage(_repository.read(_languageKey)),
      _userName = _repository.read(_nameKey) ?? '';

  static const _themeKey = 'theme_mode';
  static const _languageKey = 'language';
  static const _nameKey = 'profile_name';
  static const maxNameLength = 40;
  static const languageCodes = ['mr', 'hi', 'en'];

  final SettingsRepository _repository;
  ThemeMode _themeMode;
  String? _languageCode;
  String _userName;

  /// Empty until the user adds a name.
  String get userName => _userName;

  ThemeMode get themeMode => _themeMode;

  /// Null means "use the phone's language".
  String? get languageCode => _languageCode;

  Locale? get locale {
    final code = _languageCode;
    return code == null ? null : Locale(code);
  }

  void setThemeMode(ThemeMode mode) {
    _repository.write(_themeKey, mode.name);
    _themeMode = mode;
    notifyListeners();
  }

  void setLanguageCode(String? code) {
    assert(code == null || languageCodes.contains(code));
    _repository.write(_languageKey, code);
    _languageCode = code;
    notifyListeners();
  }

  void setUserName(String name) {
    final clean = name.trim();
    _repository.write(_nameKey, clean.isEmpty ? null : clean);
    _userName = clean;
    notifyListeners();
  }

  static ThemeMode _readTheme(String? value) =>
      ThemeMode.values.asNameMap()[value] ?? ThemeMode.system;

  static String? _readLanguage(String? value) =>
      languageCodes.contains(value) ? value : null;
}
