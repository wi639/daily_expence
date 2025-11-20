import '../models/expense.dart';
import '../models/budget.dart';
import '../models/notification.dart';

class NotificationService {
  static List<AppNotification> generateBudgetAlerts(
      List<Expense> expenses, List<Budget> budgets) {
    final List<AppNotification> alerts = [];
    final now = DateTime.now();

    for (final budget in budgets) {
      if (budget.year == now.year && budget.month == now.month) {
        final categoryExpenses = expenses
            .where((expense) =>
        expense.category == budget.category &&
            expense.date.month == now.month &&
            expense.date.year == now.year)
            .toList();

        final totalSpent = categoryExpenses.fold(
            0.0, (sum, expense) => sum + expense.amount);
        final percentage = (totalSpent / budget.amount) * 100;

        if (percentage >= 80 && percentage < 100) {
          alerts.add(AppNotification(
            id: 'budget_alert_${budget.category}',
            title: '💰 Budget Alert',
            message: 'You\'ve used ${percentage.toStringAsFixed(0)}% of your ${budget.category} budget',
            timestamp: DateTime.now(),
            type: NotificationType.budgetAlert,
          ));
        } else if (percentage >= 100) {
          alerts.add(AppNotification(
            id: 'budget_exceeded_${budget.category}',
            title: '⚠️ Budget Exceeded',
            message: 'You\'ve exceeded your ${budget.category} budget by \$${(totalSpent - budget.amount).toStringAsFixed(2)}',
            timestamp: DateTime.now(),
            type: NotificationType.budgetAlert,
          ));
        }
      }
    }

    return alerts;
  }

  static List<AppNotification> generateSpendingTrends(List<Expense> expenses) {
    final List<AppNotification> trends = [];
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1);

    // Compare with last month
    final currentMonthTotal = expenses
        .where((expense) =>
    expense.date.month == now.month && expense.date.year == now.year)
        .fold(0.0, (sum, expense) => sum + expense.amount);

    final lastMonthTotal = expenses
        .where((expense) =>
    expense.date.month == lastMonth.month &&
        expense.date.year == lastMonth.year)
        .fold(0.0, (sum, expense) => sum + expense.amount);

    if (lastMonthTotal > 0) {
      final change = ((currentMonthTotal - lastMonthTotal) / lastMonthTotal) * 100;

      if (change > 20) {
        trends.add(AppNotification(
          id: 'spending_increase',
          title: '📈 Spending Increase',
          message: 'Your spending is up ${change.toStringAsFixed(0)}% compared to last month',
          timestamp: DateTime.now(),
          type: NotificationType.spendingTrend,
        ));
      } else if (change < -20) {
        trends.add(AppNotification(
          id: 'spending_decrease',
          title: '📉 Spending Decrease',
          message: 'Great! Your spending is down ${change.abs().toStringAsFixed(0)}% compared to last month',
          timestamp: DateTime.now(),
          type: NotificationType.spendingTrend,
        ));
      }
    }

    return trends;
  }

  static List<AppNotification> generateAchievements(List<Expense> expenses) {
    final List<AppNotification> achievements = [];

    // Check for 7-day spending streak
    final streak = _calculateSpendingStreak(expenses);
    if (streak >= 7) {
      achievements.add(AppNotification(
        id: 'streak_achievement',
        title: '🔥 Amazing Streak!',
        message: 'You\'ve tracked expenses for $streak days in a row!',
        timestamp: DateTime.now(),
        type: NotificationType.achievement,
      ));
    }

    // Check for budget adherence
    if (_isWithinBudgetThisMonth(expenses)) {
      achievements.add(AppNotification(
        id: 'budget_achievement',
        title: '🎉 Budget Master!',
        message: 'You stayed within budget this month!',
        timestamp: DateTime.now(),
        type: NotificationType.achievement,
      ));
    }

    return achievements;
  }

  static int _calculateSpendingStreak(List<Expense> expenses) {
    if (expenses.isEmpty) return 0;

    final sortedExpenses = List.from(expenses)
      ..sort((a, b) => b.date.compareTo(a.date));

    int streak = 1;
    DateTime currentDate = DateTime.now();

    for (int i = 0; i < sortedExpenses.length; i++) {
      final expenseDate = DateTime(
        sortedExpenses[i].date.year,
        sortedExpenses[i].date.month,
        sortedExpenses[i].date.day,
      );

      final checkDate = DateTime(currentDate.year, currentDate.month, currentDate.day);

      if (expenseDate.isAtSameMomentAs(checkDate)) {
        currentDate = currentDate.subtract(const Duration(days: 1));
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  static bool _isWithinBudgetThisMonth(List<Expense> expenses) {
    // Simplified check - in real app, compare with actual budgets
    final now = DateTime.now();
    final thisMonthExpenses = expenses
        .where((expense) =>
    expense.date.month == now.month && expense.date.year == now.year)
        .toList();

    final total = thisMonthExpenses.fold(0.0, (sum, expense) => sum + expense.amount);

    // Assume reasonable monthly budget of $1000 for demo
    return total <= 1000;
  }

  static List<AppNotification> getAllNotifications(
      List<Expense> expenses, List<Budget> budgets) {
    final List<AppNotification> allNotifications = [];

    allNotifications.addAll(generateBudgetAlerts(expenses, budgets));
    allNotifications.addAll(generateSpendingTrends(expenses));
    allNotifications.addAll(generateAchievements(expenses));

    // Sort by timestamp (newest first)
    allNotifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return allNotifications;
  }
}