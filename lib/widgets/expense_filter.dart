import 'package:flutter/material.dart';

class ExpenseFilter extends StatefulWidget {
  final Function(String, String) onFilterChanged;
  final List<String> categories;

  const ExpenseFilter({
    super.key,
    required this.onFilterChanged,
    required this.categories,
  });

  @override
  State<ExpenseFilter> createState() => _ExpenseFilterState();
}

class _ExpenseFilterState extends State<ExpenseFilter> {
  String _selectedCategory = 'All';
  String _sortBy = 'Date';

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Category Filter
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: [
                  const DropdownMenuItem(value: 'All', child: Text('All Categories')),
                  ...widget.categories.map((category) {
                    return DropdownMenuItem(value: category, child: Text(category));
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                  widget.onFilterChanged(_selectedCategory, _sortBy);
                },
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                ),
                isDense: true,
                isExpanded: true, // Fixes overflow
              ),
            ),
            const SizedBox(width: 12),
            // Sort Filter
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _sortBy,
                items: const [
                  DropdownMenuItem(value: 'Date', child: Text('Sort by Date')),
                  DropdownMenuItem(value: 'Amount', child: Text('Sort by Amount')),
                  DropdownMenuItem(value: 'Title', child: Text('Sort by Title')),
                ],
                onChanged: (value) {
                  setState(() {
                    _sortBy = value!;
                  });
                  widget.onFilterChanged(_selectedCategory, _sortBy);
                },
                decoration: const InputDecoration(
                  labelText: 'Sort',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                ),
                isDense: true,
                isExpanded: true, // Fixes overflow
              ),
            ),
          ],
        ),
      ),
    );
  }
}