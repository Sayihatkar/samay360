import 'package:material_ui/material_ui.dart';

import '../data/database/task.dart';
import '../l10n/app_strings.dart';

/// The icon, colour and name used for each category everywhere.
extension CategoryStyle on TaskCategory {
  IconData get icon => switch (this) {
    TaskCategory.personal => Icons.person_outline,
    TaskCategory.work => Icons.work_outline,
    TaskCategory.home => Icons.home_outlined,
    TaskCategory.health => Icons.favorite_outline,
    TaskCategory.money => Icons.account_balance_wallet_outlined,
  };

  Color color(Brightness brightness) {
    final base = switch (this) {
      TaskCategory.personal => Colors.indigo,
      TaskCategory.work => Colors.orange,
      TaskCategory.home => Colors.teal,
      TaskCategory.health => Colors.pink,
      TaskCategory.money => Colors.green,
    };
    return brightness == Brightness.light ? base.shade700 : base.shade200;
  }

  String label(AppStrings strings) => switch (this) {
    TaskCategory.personal => strings.categoryPersonal,
    TaskCategory.work => strings.categoryWork,
    TaskCategory.home => strings.categoryHome,
    TaskCategory.health => strings.categoryHealth,
    TaskCategory.money => strings.categoryMoney,
  };
}

extension RepeatStyle on Repeat {
  String label(AppStrings strings) => switch (this) {
    Repeat.none => strings.repeatNone,
    Repeat.daily => strings.repeatDaily,
    Repeat.weekly => strings.repeatWeekly,
    Repeat.monthly => strings.repeatMonthly,
    Repeat.yearly => strings.repeatYearly,
  };
}
