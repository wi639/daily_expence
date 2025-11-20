import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/expense.dart';
import '../models/budget.dart';

class ExportService {
  static Future<bool> _requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  static Future<String?> exportDataToJson(
      List<Expense> expenses, List<Budget> budgets) async {
    try {
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        return null;
      }

      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        return null;
      }

      final exportData = {
        'exportedAt': DateTime.now().toIso8601String(),
        'expenses': expenses.map((e) => e.toMap()).toList(),
        'budgets': budgets.map((b) => b.toMap()).toList(),
        'summary': {
          'totalExpenses': expenses.length,
          'totalAmount': expenses.fold(0.0, (sum, e) => sum + e.amount),
          'categories': _getCategorySummary(expenses),
        }
      };

      final fileName =
          'expense_data_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(json.encode(exportData));
      return file.path;
    } catch (e) {
      return null;
    }
  }

  static Future<String?> exportDataToCsv(
      List<Expense> expenses, List<Budget> budgets) async {
    try {
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        return null;
      }

      final directory = await getExternalStorageDirectory();
      if (directory == null) {
        return null;
      }

      // Create CSV header
      final csvBuffer = StringBuffer();
      csvBuffer.writeln('Date,Title,Amount,Category');

      // Add expense data
      for (final expense in expenses) {
        csvBuffer.writeln(
            '${expense.date.toIso8601String()},'
                '"${expense.title}",'
                '${expense.amount},'
                '"${expense.category}"'
        );
      }

      // Add budget data section
      csvBuffer.writeln('\nBudgets');
      csvBuffer.writeln('Category,Amount,Year,Month');
      for (final budget in budgets) {
        csvBuffer.writeln(
            '"${budget.category}",'
                '${budget.amount},'
                '${budget.year},'
                '${budget.month}'
        );
      }

      final fileName =
          'expense_data_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(csvBuffer.toString());
      return file.path;
    } catch (e) {
      return null;
    }
  }

  static Map<String, dynamic> _getCategorySummary(List<Expense> expenses) {
    final Map<String, double> categoryTotals = {};
    for (final expense in expenses) {
      categoryTotals[expense.category] =
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }
    return categoryTotals;
  }

  static String generateShareableText(List<Expense> expenses) {
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final buffer = StringBuffer();

    buffer.writeln('💰 Expense Tracker Pro - Summary');
    buffer.writeln('📅 Generated on: ${DateTime.now().toString().substring(0, 10)}');
    buffer.writeln('📊 Total Expenses: ${expenses.length}');
    buffer.writeln('💵 Total Amount: \$${total.toStringAsFixed(2)}');
    buffer.writeln();

    // Category breakdown
    final categoryTotals = _getCategorySummary(expenses);
    buffer.writeln('📈 Category Breakdown:');
    categoryTotals.entries.forEach((entry) {
      final percentage = (entry.value / total * 100).toStringAsFixed(1);
      buffer.writeln('  • ${entry.key}: \$${entry.value.toStringAsFixed(2)} ($percentage%)');
    });

    // Recent expenses
    buffer.writeln();
    buffer.writeln('📝 Recent Expenses:');
    final recentExpenses = expenses.take(5).toList();
    for (final expense in recentExpenses) {
      buffer.writeln('  • ${expense.date.toString().substring(0, 10)}: '
          '${expense.title} - \$${expense.amount.toStringAsFixed(2)}');
    }

    return buffer.toString();
  }
}