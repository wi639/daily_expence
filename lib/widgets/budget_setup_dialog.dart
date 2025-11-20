import 'package:flutter/material.dart';
import '../models/budget.dart';

class BudgetSetupDialog extends StatefulWidget {
  final List<Budget> initialBudgets;
  final Function(List<Budget>) onSaveBudgets;

  const BudgetSetupDialog({
    super.key,
    required this.initialBudgets,
    required this.onSaveBudgets,
  });

  @override
  State<BudgetSetupDialog> createState() => _BudgetSetupDialogState();
}

class _BudgetSetupDialogState extends State<BudgetSetupDialog> {
  final List<TextEditingController> _controllers = [];
  final List<String> _categories = [
    'Food', 'Transport', 'Entertainment', 'Shopping', 'Bills', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();

    for (final category in _categories) {
      final existingBudget = widget.initialBudgets.firstWhere(
            (b) => b.category == category && b.year == now.year && b.month == now.month,
        orElse: () => Budget(category: category, amount: 0, year: now.year, month: now.month),
      );
      _controllers.add(TextEditingController(
        text: existingBudget.amount > 0 ? existingBudget.amount.toStringAsFixed(2) : '',
      ));
    }
  }

  void _saveBudgets() {
    final now = DateTime.now();
    final List<Budget> budgets = [];

    for (int i = 0; i < _categories.length; i++) {
      final amountText = _controllers[i].text;
      if (amountText.isNotEmpty) {
        final amount = double.tryParse(amountText) ?? 0;
        if (amount > 0) {
          budgets.add(Budget(
            category: _categories[i],
            amount: amount,
            year: now.year,
            month: now.month,
          ));
        }
      }
    }

    widget.onSaveBudgets(budgets);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Monthly Budgets'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextField(
                controller: _controllers[index],
                decoration: InputDecoration(
                  labelText: _categories[index],
                  border: const OutlineInputBorder(),
                  prefixText: '\$ ',
                ),
                keyboardType: TextInputType.number,
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveBudgets,
          child: const Text('Save Budgets'),
        ),
      ],
    );
  }
}