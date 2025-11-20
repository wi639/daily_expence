class ExpenseStats {
  final Map<String, double> categoryTotals;
  final Map<String, double> monthlyTotals;
  final double totalSpent;
  final int totalExpenses;
  final String topCategory;
  final double averageExpense;
  final Map<int, double> weeklySpending;

  ExpenseStats({
    required this.categoryTotals,
    required this.monthlyTotals,
    required this.totalSpent,
    required this.totalExpenses,
    required this.topCategory,
    required this.averageExpense,
    required this.weeklySpending,
  });

  double getCategoryPercentage(String category) {
    if (totalSpent == 0) return 0.0;
    return (categoryTotals[category] ?? 0) / totalSpent * 100;
  }

  String getTopCategoryName() {
    if (categoryTotals.isEmpty) return 'No data';
    return categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  double getTopCategoryAmount() {
    if (categoryTotals.isEmpty) return 0.0;
    return categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b).value;
  }
}