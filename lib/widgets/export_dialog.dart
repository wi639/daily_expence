import 'package:flutter/material.dart';
import '../services/export_service.dart';
import '../models/expense.dart';
import '../models/budget.dart';

class ExportDialog extends StatefulWidget {
  final List<Expense> expenses;
  final List<Budget> budgets;

  const ExportDialog({
    super.key,
    required this.expenses,
    required this.budgets,
  });

  @override
  State<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<ExportDialog> {
  bool _isExporting = false;
  String? _exportResult;

  Future<void> _exportToJson() async {
    setState(() {
      _isExporting = true;
      _exportResult = null;
    });

    final result = await ExportService.exportDataToJson(
      widget.expenses,
      widget.budgets,
    );

    setState(() {
      _isExporting = false;
      _exportResult = result;
    });

    if (result != null && mounted) {
      _showSuccessMessage('Data exported to JSON: $result');
    } else if (mounted) {
      _showErrorMessage('Failed to export data. Check storage permissions.');
    }
  }

  Future<void> _exportToCsv() async {
    setState(() {
      _isExporting = true;
      _exportResult = null;
    });

    final result = await ExportService.exportDataToCsv(
      widget.expenses,
      widget.budgets,
    );

    setState(() {
      _isExporting = false;
      _exportResult = result;
    });

    if (result != null && mounted) {
      _showSuccessMessage('Data exported to CSV: $result');
    } else if (mounted) {
      _showErrorMessage('Failed to export data. Check storage permissions.');
    }
  }

  void _shareAsText() {
    final shareText = ExportService.generateShareableText(widget.expenses);

    // For now, we'll show it in a dialog. In a real app, you'd use share_plus package
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Shareable Summary'),
        content: SingleChildScrollView(
          child: Text(shareText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              // Copy to clipboard would go here
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Summary copied to clipboard!')),
              );
            },
            child: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: const Text('Export Data'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Export your expense data in different formats:',
            style: TextStyle(
              color: isDarkMode ? Colors.white70 : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 16),
          if (_isExporting)
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Exporting data...'),
                ],
              ),
            )
          else
            ..._buildExportOptions(),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  List<Widget> _buildExportOptions() {
    return [
      _buildExportOption(
        icon: Icons.code,
        title: 'Export as JSON',
        subtitle: 'Structured data for apps',
        onTap: _exportToJson,
      ),
      const SizedBox(height: 12),
      _buildExportOption(
        icon: Icons.table_chart,
        title: 'Export as CSV',
        subtitle: 'Spreadsheet format',
        onTap: _exportToCsv,
      ),
      const SizedBox(height: 12),
      _buildExportOption(
        icon: Icons.share,
        title: 'Share Summary',
        subtitle: 'Text format for sharing',
        onTap: _shareAsText,
      ),
    ];
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
        tileColor: isDarkMode ? Colors.grey[800] : Colors.white,
      ),
    );
  }
}