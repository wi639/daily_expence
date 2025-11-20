import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../models/expense_stats.dart';

class StatsService {
  static ExpenseStats calculateStats(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return ExpenseStats(
        categoryTotals: {},
        monthlyTotals: {},
        totalSpent: 0.0,
        totalExpenses: 0,
        topCategory: 'No data',
        averageExpense: 0.0,
        weeklySpending: {},
      );
    }

    // Calculate category totals
    final Map<String, double> categoryTotals = {};
    for (final expense in expenses) {
      categoryTotals.update(
        expense.category,
            (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    // Calculate monthly totals
    final Map<String, double> monthlyTotals = {};
    for (final expense in expenses) {
      final monthKey = '${expense.date.month}/${expense.date.year}';
      monthlyTotals.update(
        monthKey,
            (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    // Calculate weekly spending (last 4 weeks)
    final Map<int, double> weeklySpending = {};
    final now = DateTime.now();
    for (int i = 0; i < 4; i++) {
      final weekStart = now.subtract(Duration(days: (i + 1) * 7));
      final weekEnd = now.subtract(Duration(days: i * 7));

      final weekTotal = expenses
          .where((expense) =>
      expense.date.isAfter(weekStart) &&
          expense.date.isBefore(weekEnd))
          .fold(0.0, (sum, expense) => sum + expense.amount);

      weeklySpending[i] = weekTotal;
    }

    final totalSpent = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
    final totalExpenses = expenses.length;
    final averageExpense = totalSpent / totalExpenses;

    final topCategory = categoryTotals.isNotEmpty
        ? categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : 'No data';

    return ExpenseStats(
      categoryTotals: categoryTotals,
      monthlyTotals: monthlyTotals,
      totalSpent: totalSpent,
      totalExpenses: totalExpenses,
      topCategory: topCategory,
      averageExpense: averageExpense,
      weeklySpending: weeklySpending,
    );
  }

  static List<Map<String, dynamic>> getCategoryDataForPieChart(ExpenseStats stats) {
    if (stats.categoryTotals.isEmpty) {
      return [];
    }

    return stats.categoryTotals.entries.map((entry) {
      return {
        'category': entry.key,
        'amount': entry.value,
        'percentage': stats.getCategoryPercentage(entry.key),
        'color': _getCategoryColor(entry.key),
      };
    }).toList();
  }

  static Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return const Color(0xFF4CAF50); // Green
      case 'Transport':
        return const Color(0xFF2196F3); // Blue
      case 'Entertainment':
        return const Color(0xFF9C27B0); // Purple
      case 'Shopping':
        return const Color(0xFFFF9800); // Orange
      case 'Bills':
        return const Color(0xFFF44336); // Red
      case 'Other':
        return const Color(0xFF607D8B); // Grey
      default:
        return const Color(0xFF00BCD4); // Cyan
    }
  }

  static String getCategoryIcon(String category) {
    switch (category) {
      case 'Food':
        return '🍔';
      case 'Transport':
        return '🚗';
      case 'Entertainment':
        return '🎬';
      case 'Shopping':
        return '🛍️';
      case 'Bills':
        return '📄';
      case 'Other':
        return '💰';
      default:
        return '💸';
    }
  }
}