import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../models/notification.dart';
import '../models/savings_goal.dart';

class StorageService {
  // Expense Methods
  static Future<List<Expense>> loadExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expensesData = prefs.getStringList('expenses');

      // Handle case where data might be corrupted or wrong type
      if (expensesData == null) {
        // Check if there's old string data that needs migration
        final oldData = prefs.getString('expenses');
        if (oldData != null) {
          // Migrate from old string format to list format
          await _migrateOldExpensesData(prefs, oldData);
          // Try again after migration
          final migratedData = prefs.getStringList('expenses');
          if (migratedData != null) {
            return migratedData.map((expenseJson) {
              final expenseMap = json.decode(expenseJson);
              return Expense.fromMap(expenseMap);
            }).toList();
          }
        }
        return [];
      }

      return expensesData.map((expenseJson) {
        final expenseMap = json.decode(expenseJson);
        return Expense.fromMap(expenseMap);
      }).toList();
    } catch (e) {
      print('Error loading expenses: $e');
      // Clear corrupted data and return empty list
      await _clearCorruptedExpenses();
      return [];
    }
  }

  static Future<void> saveExpenses(List<Expense> expenses) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expensesData = expenses.map((expense) => json.encode(expense.toMap())).toList();
      await prefs.setStringList('expenses', expensesData);
    } catch (e) {
      print('Error saving expenses: $e');
      rethrow;
    }
  }

  // Budget Methods
  static Future<List<Budget>> loadBudgets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final budgetsData = prefs.getStringList('budgets') ?? [];
      return budgetsData.map((budgetJson) {
        final budgetMap = json.decode(budgetJson);
        return Budget.fromMap(budgetMap);
      }).toList();
    } catch (e) {
      print('Error loading budgets: $e');
      return [];
    }
  }

  static Future<void> saveBudgets(List<Budget> budgets) async {
    final prefs = await SharedPreferences.getInstance();
    final budgetsData = budgets.map((budget) => json.encode(budget.toMap())).toList();
    await prefs.setStringList('budgets', budgetsData);
  }

  // Notification Methods
  static Future<List<AppNotification>> loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsData = prefs.getStringList('notifications') ?? [];
      return notificationsData.map((notificationJson) {
        final notificationMap = json.decode(notificationJson);
        return AppNotification.fromMap(notificationMap);
      }).toList();
    } catch (e) {
      print('Error loading notifications: $e');
      return [];
    }
  }

  static Future<void> saveNotifications(List<AppNotification> notifications) async {
    final prefs = await SharedPreferences.getInstance();
    final notificationsData = notifications.map((notification) => json.encode(notification.toMap())).toList();
    await prefs.setStringList('notifications', notificationsData);
  }

  // Savings Goal Methods
  static Future<List<SavingsGoal>> loadSavingsGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsData = prefs.getStringList('savingsGoals') ?? [];
      return goalsData.map((goalJson) {
        final goalMap = json.decode(goalJson);
        return SavingsGoal.fromMap(goalMap);
      }).toList();
    } catch (e) {
      print('Error loading savings goals: $e');
      return [];
    }
  }

  static Future<void> saveSavingsGoals(List<SavingsGoal> goals) async {
    final prefs = await SharedPreferences.getInstance();
    final goalsData = goals.map((goal) => json.encode(goal.toMap())).toList();
    await prefs.setStringList('savingsGoals', goalsData);
  }

  // Helper method to migrate old string data to list format
  static Future<void> _migrateOldExpensesData(SharedPreferences prefs, String oldData) async {
    try {
      // Try to parse the old data as JSON array
      final List<dynamic> jsonList = json.decode(oldData);
      final List<String> migratedList = jsonList.map((item) => json.encode(item)).toList();
      await prefs.setStringList('expenses', migratedList);
      await prefs.remove('expenses'); // Remove the old string key if it exists with same name
    } catch (e) {
      // If migration fails, clear the corrupted data
      print('Migration failed: $e');
      await prefs.remove('expenses');
    }
  }

  // Helper method to clear corrupted expenses data
  static Future<void> _clearCorruptedExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('expenses');
  }

  // Clear all data (for debugging/reset)
  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('expenses');
    await prefs.remove('budgets');
    await prefs.remove('notifications');
    await prefs.remove('savingsGoals');
  }

  // Export data as JSON string
  static Future<String> exportData() async {
    final expenses = await loadExpenses();
    final budgets = await loadBudgets();
    final goals = await loadSavingsGoals();

    final data = {
      'expenses': expenses.map((e) => e.toMap()).toList(),
      'budgets': budgets.map((b) => b.toMap()).toList(),
      'savingsGoals': goals.map((g) => g.toMap()).toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    };

    return json.encode(data);
  }

  // Import data from JSON string
  static Future<bool> importData(String jsonData) async {
    try {
      final data = json.decode(jsonData);

      if (data['expenses'] != null) {
        final expenses = (data['expenses'] as List).map((e) => Expense.fromMap(e)).toList();
        await saveExpenses(expenses);
      }

      if (data['budgets'] != null) {
        final budgets = (data['budgets'] as List).map((b) => Budget.fromMap(b)).toList();
        await saveBudgets(budgets);
      }

      if (data['savingsGoals'] != null) {
        final goals = (data['savingsGoals'] as List).map((g) => SavingsGoal.fromMap(g)).toList();
        await saveSavingsGoals(goals);
      }

      return true;
    } catch (e) {
      print('Error importing data: $e');
      return false;
    }
  }
}