import 'package:flutter/material.dart';
import '../models/expense.dart';

class ExpenseStats extends StatelessWidget {
  final List<Expense> expenses;

  const ExpenseStats({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const SizedBox.shrink();
    }

    final totalAmount = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
    final averageAmount = totalAmount / expenses.length;
    final highestExpense = expenses.isNotEmpty ? expenses.reduce((a, b) => a.amount > b.amount ? a : b) : null;

    final categoryTotals = _calculateCategoryTotals();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Expense Statistics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatRow('Total Expenses', '\$${totalAmount.toStringAsFixed(2)}'),
            _buildStatRow('Average Expense', '\$${averageAmount.toStringAsFixed(2)}'),
            _buildStatRow('Number of Expenses', expenses.length.toString()),
            if (highestExpense != null)
              _buildStatRow('Highest Expense', '\$${highestExpense.amount.toStringAsFixed(2)} - ${highestExpense.title}'),
            const SizedBox(height: 16),
            const Text(
              'Spending by Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...categoryTotals.entries.map((entry) =>
                _buildCategoryRow(entry.key, entry.value, totalAmount)
            ).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(String category, double amount, double total) {
    final percentage = total > 0 ? (amount / total * 100) : 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(category),
          ),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(_getCategoryColor(category)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${percentage.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, double> _calculateCategoryTotals() {
    final Map<String, double> totals = {};
    for (final expense in expenses) {
      totals.update(
        expense.category,
            (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return totals;
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.green;
      case 'Transport':
        return Colors.blue;
      case 'Entertainment':
        return Colors.purple;
      case 'Shopping':
        return Colors.orange;
      case 'Bills':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}