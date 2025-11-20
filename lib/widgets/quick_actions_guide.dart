import 'package:flutter/material.dart';

class QuickActionsGuide extends StatelessWidget {
  final VoidCallback onDismiss;

  const QuickActionsGuide({super.key, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.blue[800] : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rocket_launch, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                'Quick Actions Available!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: onDismiss,
                color: Colors.blue,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Long-press the app icon on your home screen to access quick actions:',
            style: TextStyle(
              color: isDarkMode ? Colors.blue[100] : Colors.blue[800],
            ),
          ),
          const SizedBox(height: 8),
          _buildQuickActionItem('➕ Add Expense', 'Instantly add new expenses'),
          _buildQuickActionItem('📊 View Stats', 'Jump to analytics dashboard'),
          _buildQuickActionItem('💰 Budgets', 'Quick budget management'),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}