import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../widgets/expense_list.dart';

class SearchExpensesScreen extends StatefulWidget {
  final List<Expense> expenses;
  final Function(String) onDeleteExpense;

  const SearchExpensesScreen({
    super.key,
    required this.expenses,
    required this.onDeleteExpense,
  });

  @override
  State<SearchExpensesScreen> createState() => _SearchExpensesScreenState();
}

class _SearchExpensesScreenState extends State<SearchExpensesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Expense> _filteredExpenses = [];
  String _selectedCategory = 'All';
  String _sortBy = 'Date (Newest)';

  final List<String> _categories = [
    'All', 'Food', 'Transport', 'Entertainment', 'Shopping', 'Bills', 'Other'
  ];

  final List<String> _sortOptions = [
    'Date (Newest)',
    'Date (Oldest)',
    'Amount (High to Low)',
    'Amount (Low to High)',
    'Title (A-Z)',
    'Title (Z-A)',
  ];

  @override
  void initState() {
    super.initState();
    _filteredExpenses = List.from(widget.expenses);
    _sortExpenses();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _filterExpenses();
  }

  void _filterExpenses() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredExpenses = widget.expenses.where((expense) {
        final matchesSearch = expense.title.toLowerCase().contains(query) ||
            expense.category.toLowerCase().contains(query) ||
            (expense.notes.isNotEmpty && expense.notes.toLowerCase().contains(query));

        final matchesCategory = _selectedCategory == 'All' ||
            expense.category == _selectedCategory;

        return matchesSearch && matchesCategory;
      }).toList();

      _sortExpenses();
    });
  }

  void _sortExpenses() {
    setState(() {
      switch (_sortBy) {
        case 'Date (Newest)':
          _filteredExpenses.sort((a, b) => b.date.compareTo(a.date));
          break;
        case 'Date (Oldest)':
          _filteredExpenses.sort((a, b) => a.date.compareTo(b.date));
          break;
        case 'Amount (High to Low)':
          _filteredExpenses.sort((a, b) => b.amount.compareTo(a.amount));
          break;
        case 'Amount (Low to High)':
          _filteredExpenses.sort((a, b) => a.amount.compareTo(b.amount));
          break;
        case 'Title (A-Z)':
          _filteredExpenses.sort((a, b) => a.title.compareTo(b.title));
          break;
        case 'Title (Z-A)':
          _filteredExpenses.sort((a, b) => b.title.compareTo(a.title));
          break;
      }
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _selectedCategory = 'All';
      _sortBy = 'Date (Newest)';
      _filteredExpenses = List.from(widget.expenses);
      _sortExpenses();
    });
  }

  double get _totalFilteredAmount {
    return _filteredExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Expenses'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _clearSearch,
            tooltip: 'Clear All Filters',
          ),
        ],
      ),
      body: Column(
        children: [
          // 🥈 SEARCH BAR
          _buildSearchBar(),

          // 🥈 FILTER AND SORT CONTROLS
          _buildFilterControls(),

          // 🥈 SEARCH RESULTS INFO
          _buildResultsInfo(),

          // EXPENSE LIST
          Expanded(
            child: _filteredExpenses.isEmpty && _searchController.text.isEmpty
                ? _buildEmptyState()
                : ExpenseList(
              expenses: _filteredExpenses,
              onDeleteExpense: (expenseId) {
                widget.onDeleteExpense(expenseId);
                // Update filtered list after deletion
                _filterExpenses();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.blue[50],
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by title, category, or notes...',
          prefixIcon: const Icon(Icons.search, color: Colors.blue),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear, color: Colors.grey),
            onPressed: () {
              _searchController.clear();
              _filterExpenses();
            },
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterControls() {
    return Container(
      color: Colors.grey[50],
      padding: const EdgeInsets.all(12), // Reduced padding
      child: Row(
        children: [
          // CATEGORY FILTER - SIMPLIFIED
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 11, // Smaller font
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Container(
                  height: 36, // Fixed height
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[400]!),
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                  ),
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    items: _categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(
                          category,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value!;
                        _filterExpenses();
                      });
                    },
                    isExpanded: true,
                    underline: const SizedBox(), // Remove default underline
                    icon: const Icon(Icons.arrow_drop_down, size: 20),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8), // Reduced spacing

          // SORT DROPDOWN - SIMPLIFIED
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    'Sort by',
                    style: TextStyle(
                      fontSize: 11, // Smaller font
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Container(
                  height: 36, // Fixed height
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[400]!),
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                  ),
                  child: DropdownButton<String>(
                    value: _sortBy,
                    items: _sortOptions.map((option) {
                      return DropdownMenuItem(
                        value: option,
                        child: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _sortBy = value!;
                        _sortExpenses();
                      });
                    },
                    isExpanded: true,
                    underline: const SizedBox(), // Remove default underline
                    icon: const Icon(Icons.arrow_drop_down, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), // Reduced vertical padding
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // SIMPLE TEXT - NO COLUMN
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_filteredExpenses.length} expense${_filteredExpenses.length == 1 ? '' : 's'} found',
                  style: const TextStyle(
                    fontSize: 13, // Slightly smaller
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_filteredExpenses.isNotEmpty) ...[
                  const SizedBox(height: 1), // Minimal spacing
                  Text(
                    'Total: \$${_totalFilteredAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 11, // Smaller
                      color: Colors.grey,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_searchController.text.isNotEmpty || _selectedCategory != 'All')
            TextButton(
              onPressed: _clearSearch,
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                minimumSize: const Size(0, 28), // Smaller button
              ),
              child: const Text(
                'Clear',
                style: TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasActiveFilters = _searchController.text.isNotEmpty || _selectedCategory != 'All';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasActiveFilters ? Icons.search_off : Icons.receipt_long,
                size: 48, // Smaller icon
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(
                hasActiveFilters ? 'No matching expenses' : 'No expenses yet',
                style: const TextStyle(
                  fontSize: 14, // Smaller
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  hasActiveFilters
                      ? 'Try adjusting your search or filters'
                      : 'Start by adding your first expense!',
                  style: const TextStyle(
                    fontSize: 11, // Smaller
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (hasActiveFilters) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _clearSearch,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue,
                  ),
                  child: const Text('Clear Search'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}