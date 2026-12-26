import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../l10n/app_strings.dart';
import '../home/home_controller.dart';
import '../home/home_screen.dart';
import '../planner/planner_screen.dart';
import '../profile/profile_screen.dart';
import '../reminders/reminder_coordinator.dart';
import '../reminders/reminder_prompts.dart';
import '../reports/reports_screen.dart';
import '../tasks/task_actions.dart';
import '../trash/trash_screen.dart';

/// The five destinations. Add opens the task form; the others are pages.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.controller,
    required this.settings,
    this.reminders,
  });

  final HomeController controller;
  final AppSettings settings;

  /// Null in tests that do not involve notifications.
  final ReminderCoordinator? reminders;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  static const _plannerItem = 1;
  static const _addItem = 2;
  static const _railBreakpoint = 840.0;

  int _item = 0;
  DateTime? _plannerDay;
  bool _askedNotifications = false;
  bool _askedExact = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.reminders?.addListener(_offerPermissions);
    // Reminders may already be ready.
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerPermissions());
  }

  /// Explains and asks, at most once each per app start, when a task actually
  /// has a reminder waiting.
  Future<void> _offerPermissions() async {
    final reminders = widget.reminders;
    if (reminders == null ||
        _asking ||
        !mounted ||
        !reminders.isReady ||
        !reminders.hasUpcomingReminders) {
      return;
    }
    // The task form may still be closing; wait until this screen is on top.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _offerPermissions());
      return;
    }
    _asking = true;
    try {
      if (!reminders.notificationsAllowed && !_askedNotifications) {
        _askedNotifications = true;
        await askForNotifications(context, reminders);
      }
      if (mounted &&
          reminders.notificationsAllowed &&
          !reminders.exactAllowed &&
          !_askedExact) {
        _askedExact = true;
        await askForExactAlarms(context, reminders);
      }
    } finally {
      _asking = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.reminders?.removeListener(_offerPermissions);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The date may have changed while the app was in the background.
    // Permissions, the clock or the time zone may have changed too.
    if (state == AppLifecycleState.resumed) {
      widget.controller.load();
      final reminders = widget.reminders;
      if (reminders != null) unawaited(reminders.refresh());
    }
  }

  void _select(int item) {
    if (item == _addItem) {
      openTaskEditor(
        context,
        widget.controller,
        day: _item == _plannerItem ? _plannerDay : null,
      );
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _item = item);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final destinations = [
      (Icons.home_outlined, Icons.home, strings.navHome),
      (Icons.calendar_month_outlined, Icons.calendar_month, strings.navPlanner),
      (Icons.add_circle, Icons.add_circle, strings.navAdd),
      (Icons.bar_chart_outlined, Icons.bar_chart, strings.navReports),
      (Icons.person_outline, Icons.person, strings.navProfile),
    ];
    // The pages skip the Add item.
    final page = _item > _addItem ? _item - 1 : _item;
    final pages = IndexedStack(
      index: page,
      children: [
        HomeScreen(
          controller: widget.controller,
          settings: widget.settings,
          reminders: widget.reminders,
          onOpenPlanner: () => _select(_plannerItem),
        ),
        PlannerScreen(
          controller: widget.controller,
          onDayChanged: (day) => _plannerDay = day,
        ),
        ReportsScreen(controller: widget.controller),
        ProfileScreen(
          settings: widget.settings,
          reminders: widget.reminders,
          onOpenTrash: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TrashScreen(controller: widget.controller),
            ),
          ),
        ),
      ],
    );
    final wide = MediaQuery.sizeOf(context).width >= _railBreakpoint;
    return Scaffold(
      body: wide
          ? Row(
              children: [
                SafeArea(
                  child: NavigationRail(
                    scrollable: true,
                    selectedIndex: _item,
                    onDestinationSelected: _select,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final (i, (icon, selected, label))
                          in destinations.indexed)
                        NavigationRailDestination(
                          icon: Icon(icon, key: Key('nav-$i')),
                          selectedIcon: Icon(selected),
                          label: Text(label),
                        ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages),
              ],
            )
          : pages,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _item,
              onDestinationSelected: _select,
              destinations: [
                for (final (i, (icon, selected, label)) in destinations.indexed)
                  NavigationDestination(
                    key: Key('nav-$i'),
                    icon: Icon(icon, size: i == _addItem ? 34 : null),
                    selectedIcon: Icon(selected),
                    label: label,
                  ),
              ],
            ),
    );
  }
}
