import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../app/app_settings.dart';
import '../../design/layout.dart';
import '../../l10n/app_strings.dart';
import '../reminders/reminder_cards.dart';
import '../reminders/reminder_coordinator.dart';

/// Name, language, theme and information about the app.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.settings,
    this.reminders,
    this.onOpenTrash,
  });

  final AppSettings settings;
  final ReminderCoordinator? reminders;
  final VoidCallback? onOpenTrash;

  Future<void> _editName(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: settings.userName),
    );
    if (name != null) settings.setUserName(name);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.navProfile)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final name = settings.userName;
          // Each language is named in its own script so it can be found.
          final languages = <String?, String>{
            null: strings.systemDefault,
            'mr': 'मराठी',
            'hi': 'हिन्दी',
            'en': 'English',
          };
          final themes = <ThemeMode, String>{
            ThemeMode.system: strings.systemDefault,
            ThemeMode.light: strings.lightTheme,
            ThemeMode.dark: strings.darkTheme,
          };
          return PageBody(
            children: [
              Card(
                child: ListTile(
                  key: const Key('edit-name'),
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    radius: 28,
                    child: name.isEmpty
                        ? const Icon(Icons.person)
                        : Text(name.characters.first.toUpperCase()),
                  ),
                  title: Text(
                    name.isEmpty ? strings.addYourName : name,
                    style: theme.textTheme.titleLarge,
                  ),
                  subtitle: Text(strings.nameHint),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editName(context),
                ),
              ),
              if (onOpenTrash != null) ...[
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    key: const Key('open-trash'),
                    leading: const Icon(Icons.delete_outline),
                    title: Text(strings.recycleBin),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: onOpenTrash,
                  ),
                ),
              ],
              SectionTitle(strings.language),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in languages.entries)
                    ChoiceChip(
                      label: Text(entry.value),
                      selected: settings.languageCode == entry.key,
                      onSelected: (_) => settings.setLanguageCode(entry.key),
                    ),
                ],
              ),
              SectionTitle(strings.theme),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in themes.entries)
                    ChoiceChip(
                      label: Text(entry.value),
                      selected: settings.themeMode == entry.key,
                      onSelected: (_) => settings.setThemeMode(entry.key),
                    ),
                ],
              ),
              if (reminders case final reminders?)
                ReminderSettings(reminders: reminders),
              SectionTitle(strings.about),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: Text(strings.privacyTitle),
                      subtitle: Text(strings.privacyText),
                    ),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(strings.licences),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: 'SAMAY360',
                        applicationVersion: appVersion,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(strings.version),
                      subtitle: const Text(appVersion),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_name.text);

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(strings.yourName),
      content: TextField(
        key: const Key('name-field'),
        controller: _name,
        autofocus: true,
        maxLength: AppSettings.maxNameLength,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        TextButton(
          key: const Key('name-save'),
          onPressed: _save,
          child: Text(strings.save),
        ),
      ],
    );
  }
}
