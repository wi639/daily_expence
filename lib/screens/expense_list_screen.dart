import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../models/notification.dart';
import '../widgets/expense_list.dart';
import '../widgets/add_expense_dialog.dart';
import '../widgets/expense_stats.dart';
import '../widgets/expense_filter.dart';
import '../widgets/budget_card.dart';
import '../widgets/budget_setup_dialog.dart';
import '../widgets/monthly_report.dart';
import '../widgets/export_dialog.dart';
import '../widgets/notification_bell.dart';
import '../widgets/notifications_panel.dart';
import '../widgets/search_bar.dart' as custom;
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  List<Expense> _expenses = [];
  List<Expense> _filteredExpenses = [];
  List<Budget> _budgets = [];
  List<AppNotification> _notifications = [];
  String _currentCategoryFilter = 'All';
  String _currentSort = 'Date';
  String _searchQuery = '';
  bool _isLoading = true;
  int _selectedTab = 0;
  bool _showWelcomeMessage = true;
  bool _showNotificationsPanel = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final loadedExpenses = await StorageService.loadExpenses();
    final loadedBudgets = await StorageService.loadBudgets();
    final loadedNotifications = await StorageService.loadNotifications();

    final newNotifications = NotificationService.getAllNotifications(
        loadedExpenses,
        loadedBudgets
    );

    final allNotifications = _mergeNotifications(loadedNotifications, newNotifications);

    setState(() {
      _expenses = loadedExpenses;
      _budgets = loadedBudgets;
      _notifications = allNotifications;
      _isLoading = false;
    });

    _saveNotifications();
    _applyFilters();
  }

  List<AppNotification> _mergeNotifications(
      List<AppNotification> existing, List<AppNotification> newOnes) {
    final Map<String, AppNotification> merged = {};

    for (final notification in existing) {
      merged[notification.id] = notification;
    }

    for (final notification in newOnes) {
      if (!merged.containsKey(notification.id)) {
        merged[notification.id] = notification;
      }
    }

    return merged.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  void _saveExpenses() async {
    await StorageService.saveExpenses(_expenses);
  }

  void _saveBudgets() async {
    await StorageService.saveBudgets(_budgets);
  }

  void _saveNotifications() async {
    await StorageService.saveNotifications(_notifications);
  }

  void _addNewExpense(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AddExpenseDialog(
        onAddExpense: (newExpense) {
          setState(() {
            _expenses.add(newExpense);
            _saveExpenses();
            _generateNewNotifications();
            _applyFilters();
          });
        },
      ),
    );
  }

  void _generateNewNotifications() {
    final newNotifications = NotificationService.getAllNotifications(_expenses, _budgets);
    final mergedNotifications = _mergeNotifications(_notifications, newNotifications);

    setState(() {
      _notifications = mergedNotifications;
    });
    _saveNotifications();
  }

  void _setupBudgets(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => BudgetSetupDialog(
        initialBudgets: _budgets,
        onSaveBudgets: (newBudgets) {
          setState(() {
            _budgets = newBudgets;
            _saveBudgets();
            _generateNewNotifications();
          });
        },
      ),
    );
  }

  void _exportData(BuildContext context) {
    if (_expenses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data to export')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => ExportDialog(
        expenses: _expenses,
        budgets: _budgets,
      ),
    );
  }

  void _deleteExpense(String expenseId) {
    setState(() {
      _expenses.removeWhere((expense) => expense.id == expenseId);
      _saveExpenses();
      _generateNewNotifications();
      _applyFilters();
    });
  }

  void _markNotificationAsRead(String notificationId) {
    setState(() {
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = AppNotification(
          id: _notifications[index].id,
          title: _notifications[index].title,
          message: _notifications[index].message,
          timestamp: _notifications[index].timestamp,
          type: _notifications[index].type,
          isRead: true,
        );
        _saveNotifications();
      }
    });
  }

  void _deleteNotification(String notificationId) {
    setState(() {
      _notifications.removeWhere((n) => n.id == notificationId);
      _saveNotifications();
    });
  }

  void _toggleNotificationsPanel() {
    setState(() {
      _showNotificationsPanel = !_showNotificationsPanel;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
    _applyFilters();
  }

  void _clearSearch() {
    setState(() {
      _searchQuery = '';
    });
    _applyFilters();
  }

  void _applyFilters() {
    List<Expense> filtered = _expenses;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((expense) =>
      expense.title.toLowerCase().contains(_searchQuery) ||
          expense.category.toLowerCase().contains(_searchQuery) ||
          expense.amount.toString().contains(_searchQuery)
      ).toList();
    }

    // Apply category filter
    if (_currentCategoryFilter != 'All') {
      filtered = filtered.where((expense) => expense.category == _currentCategoryFilter).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      switch (_currentSort) {
        case 'Amount':
          return b.amount.compareTo(a.amount);
        case 'Title':
          return a.title.compareTo(b.title);
        case 'Date':
        default:
          return b.date.compareTo(a.date);
      }
    });

    setState(() {
      _filteredExpenses = filtered;
    });
  }

  void _onFilterChanged(String category, String sortBy) {
    setState(() {
      _currentCategoryFilter = category;
      _currentSort = sortBy;
    });
    _applyFilters();
  }

  List<String> get _allCategories {
    final categories = _expenses.map((e) => e.category).toSet().toList();
    categories.sort();
    return categories;
  }

  Widget _buildExpensesTab() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        if (_showWelcomeMessage && _expenses.isEmpty) _buildWelcomeBanner(isDarkMode),

        BudgetCard(
          expenses: _expenses,
          budgets: _budgets,
          onEditBudget: () => _setupBudgets(context),
        ),

        ExpenseStats(expenses: _expenses),

        custom.CustomSearchBar(
          onSearchChanged: _onSearchChanged,
          onClearSearch: _clearSearch,
        ),

        ExpenseFilter(
          onFilterChanged: _onFilterChanged,
          categories: _allCategories,
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Expenses (${_filteredExpenses.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (_searchQuery.isNotEmpty)
                Chip(
                  label: Text('Search: "$_searchQuery"'),
                  onDeleted: _clearSearch,
                )
              else
                Text(
                  'Filtered: $_currentCategoryFilter',
                  style: TextStyle(
                    color: isDarkMode ? Colors.grey[400] : Colors.grey,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),

        Expanded(
          child: ExpenseList(
            expenses: _filteredExpenses,
            onDeleteExpense: _deleteExpense,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsTab() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      children: [
        if (_showWelcomeMessage && _expenses.isEmpty) _buildWelcomeBanner(isDarkMode),
        MonthlyReport(expenses: _expenses),
        ExpenseStats(expenses: _expenses),
        BudgetCard(
          expenses: _expenses,
          budgets: _budgets,
          onEditBudget: () => _setupBudgets(context),
        ),
      ],
    );
  }

  Widget _buildWelcomeBanner(bool isDarkMode) {
    final bannerColor = isDarkMode ? Colors.blue[800]! : Colors.blue[100]!;
    final borderColor = isDarkMode ? Colors.blue[600]! : Colors.blue[200]!;
    final textColor = isDarkMode ? Colors.blue[100]! : Colors.blue[800]!;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.emoji_emotions, size: 40, color: textColor),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to Expense Tracker Pro!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Start by adding your first expense to track your spending.',
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _showWelcomeMessage = false;
                        });
                        _addNewExpense(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode ? Colors.blue[600] : Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: const Text('Add First Expense'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showWelcomeMessage = false;
                        });
                      },
                      child: Text(
                        'Dismiss',
                        style: TextStyle(
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _showWelcomeMessage = false;
              });
            },
            icon: Icon(Icons.close, size: 20, color: textColor),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.blue,
          ),
        ),
      );
    }

    if (_showNotificationsPanel) {
      return NotificationsPanel(
        notifications: _notifications,
        onMarkAsRead: _markNotificationAsRead,
        onDeleteNotification: _deleteNotification,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker Pro'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          NotificationBell(
            notifications: _notifications,
            onTap: _toggleNotificationsPanel,
          ),
          IconButton(
            icon: const Icon(Icons.import_export),
            onPressed: () => _exportData(context),
            tooltip: 'Export Data',
          ),
          IconButton(
            icon: const Icon(Icons.savings),
            onPressed: () => _setupBudgets(context),
            tooltip: 'Set Budgets',
          ),
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Change theme in your device settings'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Toggle Theme',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[800] : Colors.blue[50],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton(0, 'Expenses', Icons.list, isDarkMode),
                ),
                Expanded(
                  child: _buildTabButton(1, 'Analytics', Icons.analytics, isDarkMode),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _selectedTab == 0 ? _buildExpensesTab() : _buildAnalyticsTab(),
      floatingActionButton: _selectedTab == 0 ? FloatingActionButton(
        onPressed: () => _addNewExpense(context),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ) : null,
    );
  }

  Widget _buildTabButton(int tabIndex, String title, IconData icon, bool isDarkMode) {
    final isSelected = _selectedTab == tabIndex;
    final selectedColor = Colors.blue;
    final unselectedColor = isDarkMode ? Colors.grey[400] : Colors.blue;

    return Material(
      color: isSelected ? selectedColor : Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedTab = tabIndex;
          });
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : unselectedColor,
              size: 20,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : unselectedColor,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}