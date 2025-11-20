import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../models/budget.dart';

class BudgetCard extends StatelessWidget {
  final List<Expense> expenses;
  final List<Budget> budgets;
  final Function() onEditBudget;

  const BudgetCard({
    super.key,
    required this.expenses,
    required this.budgets,
    required this.onEditBudget,
  });

  double _getCategorySpent(String category) {
    final now = DateTime.now();
    return expenses
        .where((expense) =>
    expense.category == category &&
        expense.date.month == now.month &&
        expense.date.year == now.year)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  double _getCategoryBudget(String category) {
    final now = DateTime.now();
    try {
      final budget = budgets.firstWhere(
            (b) => b.category == category && b.year == now.year && b.month == now.month,
      );
      return budget.amount;
    } catch (e) {
      return 0.0;
    }
  }

  List<String> get _allCategories {
    final allCats = expenses.map((e) => e.category).toSet().toList();
    allCats.sort();
    return allCats;
  }

  @override
  Widget build(BuildContext context) {
    final categoriesWithData = _allCategories.where((category) {
      final spent = _getCategorySpent(category);
      final budget = _getCategoryBudget(category);
      return spent > 0 || budget > 0;
    }).toList();

    if (categoriesWithData.isEmpty) {
      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Monthly Budgets',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: onEditBudget,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'No budget data yet!\nSet budgets to track your spending limits.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Monthly Budgets',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: onEditBudget,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...categoriesWithData.map((category) {
              final spent = _getCategorySpent(category);
              final budget = _getCategoryBudget(category);
              final percentage = budget > 0 ? spent / budget : 0;
              final isOverBudget = percentage > 1;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          category,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '\$${spent.toStringAsFixed(2)} / \$${budget.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: isOverBudget ? Colors.red : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage > 1 ? 1.0 : percentage.toDouble(),
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isOverBudget ? Colors.red : Colors.green,
                      ),
                    ),
                    if (isOverBudget)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Over budget by \$${(spent - budget).toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}