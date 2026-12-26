import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/database/app_database.dart';
import '../data/database/open_app_database.dart';
import '../data/database/settings_repository.dart';
import '../data/database/task_repository.dart';
import '../design/app_theme.dart';
import '../features/home/home_controller.dart';
import '../features/reminders/local_notifications_gateway.dart';
import '../features/reminders/reminder_coordinator.dart';
import '../features/reminders/reminder_gateway.dart';
import '../features/shell/app_shell.dart';
import '../l10n/app_strings.dart';
import 'app_settings.dart';

/// Opens the database once, then shows the app or a readable error.
class Samay360Bootstrap extends StatefulWidget {
  const Samay360Bootstrap({
    super.key,
    this.openDatabase = openAppDatabase,
    this.createGateway = LocalNotificationsGateway.new,
  });

  final Future<AppDatabase> Function() openDatabase;
  final ReminderGateway Function() createGateway;

  @override
  State<Samay360Bootstrap> createState() => _Samay360BootstrapState();
}

class _Samay360BootstrapState extends State<Samay360Bootstrap> {
  AppDatabase? _database;
  AppSettings? _settings;
  HomeController? _home;
  ReminderCoordinator? _reminders;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    setState(() => _failed = false);
    AppDatabase? database;
    try {
      database = await widget.openDatabase();
      final settings = AppSettings(SettingsRepository(database));
      final home = HomeController(TaskRepository(database));
      home.load();
      if (!mounted) {
        database.close();
        return;
      }
      final reminders = ReminderCoordinator(
        gateway: widget.createGateway(),
        controller: home,
        settings: settings,
      );
      setState(() {
        _reminders = reminders;
        _database = database;
        _settings = settings;
        _home = home;
      });
      // The screen does not wait for Android's notification services.
      unawaited(reminders.start());
    } catch (error, stack) {
      // Data is never deleted here: the user can retry.
      database?.close();
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _reminders?.dispose();
    _home?.dispose();
    _settings?.dispose();
    _database?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    final home = _home;
    if (settings == null || home == null) {
      return Samay360App(
        home: _failed
            ? _StartupError(onRetry: _open)
            : const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Samay360App(
        themeMode: settings.themeMode,
        locale: settings.locale,
        home: AppShell(
          controller: home,
          settings: settings,
          reminders: _reminders,
        ),
      ),
    );
  }
}

/// The MaterialApp with themes and the three supported languages.
class Samay360App extends StatelessWidget {
  const Samay360App({
    super.key,
    required this.home,
    this.themeMode = ThemeMode.system,
    this.locale,
  });

  final Widget home;
  final ThemeMode themeMode;

  /// Null follows the phone's language.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAMAY360',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: const [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: home,
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                Text(strings.startupError, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: onRetry, child: Text(strings.retry)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
