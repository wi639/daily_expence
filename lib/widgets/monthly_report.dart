import 'package:flutter/material.dart';
import '../models/expense.dart';

class MonthlyReport extends StatelessWidget {
  final List<Expense> expenses;

  const MonthlyReport({super.key, required this.expenses});

  Map<String, double> _getMonthlySpending() {
    final Map<String, double> monthlyData = {};

    for (final expense in expenses) {
      final monthKey = '${expense.date.year}-${expense.date.month}';
      monthlyData[monthKey] = (monthlyData[monthKey] ?? 0) + expense.amount;
    }

    return monthlyData;
  }

  double _getCurrentMonthSpending() {
    final now = DateTime.now();
    return expenses
        .where((expense) => expense.date.month == now.month && expense.date.year == now.year)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  double _getLastMonthSpending() {
    final now = DateTime.now();
    final lastMonth = now.month == 1 ? DateTime(now.year - 1, 12) : DateTime(now.year, now.month - 1);

    return expenses
        .where((expense) => expense.date.month == lastMonth.month && expense.date.year == lastMonth.year)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  String _getMonthName(String monthKey) {
    final parts = monthKey.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);

    final monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${monthNames[month - 1]} $year';
  }

  @override
  Widget build(BuildContext context) {
    final monthlyData = _getMonthlySpending();
    final currentMonthSpending = _getCurrentMonthSpending();
    final lastMonthSpending = _getLastMonthSpending();
    final spendingChange = currentMonthSpending - lastMonthSpending;
    final changePercentage = lastMonthSpending > 0 ? (spendingChange / lastMonthSpending * 100) : 0;

    final sortedMonths = monthlyData.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Analytics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Current vs Last Month Comparison
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'This Month',
                    '\$${currentMonthSpending.toStringAsFixed(2)}',
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Last Month',
                    '\$${lastMonthSpending.toStringAsFixed(2)}',
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Change Indicator
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: spendingChange >= 0 ? Colors.red[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    spendingChange >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    color: spendingChange >= 0 ? Colors.red : Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${spendingChange >= 0 ? '+' : ''}\$${spendingChange.abs().toStringAsFixed(2)} '
                        '(${changePercentage.abs().toStringAsFixed(1)}%) '
                        '${spendingChange >= 0 ? 'more' : 'less'} than last month',
                    style: TextStyle(
                      color: spendingChange >= 0 ? Colors.red : Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Monthly Breakdown
            const Text(
              'Monthly Breakdown',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            if (sortedMonths.isEmpty)
              const Text(
                'No data available',
                style: TextStyle(color: Colors.grey),
              )
            else
              ...sortedMonths.take(6).map((monthKey) {
                final amount = monthlyData[monthKey]!;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(_getMonthName(monthKey)),
                      ),
                      Expanded(
                        flex: 3,
                        child: LinearProgressIndicator(
                          value: amount / monthlyData.values.reduce((a, b) => a > b ? a : b),
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _getColorForAmount(amount),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '\$${amount.toStringAsFixed(2)}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.w500),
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

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForAmount(double amount) {
    if (amount > 500) return Colors.red;
    if (amount > 300) return Colors.orange;
    if (amount > 100) return Colors.yellow[700]!;
    return Colors.green;
  }
}