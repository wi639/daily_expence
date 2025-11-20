import 'package:quick_actions/quick_actions.dart';

class QuickActionsService {
  static final QuickActions _quickActions = QuickActions();

  static void initializeQuickActions({
    required Function(String) onQuickAction,
  }) {
    _quickActions.initialize(onQuickAction);

    _quickActions.setShortcutItems(<ShortcutItem>[
      const ShortcutItem(
        type: 'add_expense',
        localizedTitle: 'Add Expense',
        icon: 'ic_add', // You'll need to add these icons to your project
      ),
      const ShortcutItem(
        type: 'view_stats',
        localizedTitle: 'View Stats',
        icon: 'ic_stats', // You'll need to add these icons to your project
      ),
      const ShortcutItem(
        type: 'view_budgets',
        localizedTitle: 'Budgets',
        icon: 'ic_budget', // You'll need to add these icons to your project
      ),
    ]);
  }

  static void handleQuickAction(
      String type, {
        required Function() onAddExpense,
        required Function() onViewStats,
        required Function() onViewBudgets,
      }) {
    switch (type) {
      case 'add_expense':
        onAddExpense();
        break;
      case 'view_stats':
        onViewStats();
        break;
      case 'view_budgets':
        onViewBudgets();
        break;
      default:
      // Handle unknown action type
        break;
    }
  }

  // Method to update quick actions dynamically if needed
  static void updateQuickActions() {
    _quickActions.setShortcutItems(<ShortcutItem>[
      const ShortcutItem(
        type: 'add_expense',
        localizedTitle: 'Add Expense',
        icon: 'ic_add',
      ),
      const ShortcutItem(
        type: 'view_stats',
        localizedTitle: 'View Stats',
        icon: 'ic_stats',
      ),
      const ShortcutItem(
        type: 'view_budgets',
        localizedTitle: 'Budgets',
        icon: 'ic_budget',
      ),
    ]);
  }

  // Method to clear quick actions
  static void clearQuickActions() {
    _quickActions.clearShortcutItems();
  }
}