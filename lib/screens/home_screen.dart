import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../models/budget.dart';
import '../models/notification.dart';
import '../models/savings_goal.dart';
import '../widgets/add_expense_dialog.dart';
import '../widgets/budget_setup_dialog.dart';
import '../widgets/savings_goal_dialog.dart';
import '../widgets/notifications_panel.dart';
import '../widgets/search_expenses_screen.dart';
import '../screens/statistics_screen.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../services/quick_actions_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Expense> _expenses = [];
  List<Budget> _budgets = [];
  List<AppNotification> _notifications = [];
  List<SavingsGoal> _savingsGoals = [];
  bool _isLoading = true;
  bool _showNotificationsPanel = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _initializeQuickActions();
  }

  void _initializeQuickActions() {
    QuickActionsService.initializeQuickActions(
      onQuickAction: (String shortcutType) {
        _handleQuickAction(shortcutType);
      },
    );
  }

  void _handleQuickAction(String type) {
    QuickActionsService.handleQuickAction(
      type,
      onAddExpense: () => _addNewExpense(context),
      onViewStats: () => _navigateToStatistics(context),
      onViewBudgets: () => _setupBudgets(context),
    );
  }

  void _loadData() async {
    final loadedExpenses = await StorageService.loadExpenses();
    final loadedBudgets = await StorageService.loadBudgets();
    final loadedNotifications = await StorageService.loadNotifications();
    final loadedGoals = await StorageService.loadSavingsGoals();

    final newNotifications = NotificationService.getAllNotifications(
        loadedExpenses,
        loadedBudgets
    );

    final allNotifications = _mergeNotifications(loadedNotifications, newNotifications);

    setState(() {
      _expenses = loadedExpenses;
      _budgets = loadedBudgets;
      _notifications = allNotifications;
      _savingsGoals = loadedGoals;
      _isLoading = false;
    });

    _saveNotifications();
  }

  List<AppNotification> _mergeNotifications(List<AppNotification> existing, List<AppNotification> newOnes) {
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

  void _saveNotifications() async {
    await StorageService.saveNotifications(_notifications);
  }

  void _saveGoals() async {
    await StorageService.saveSavingsGoals(_savingsGoals);
  }

  void _addNewExpense(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AddExpenseDialog(
        onAddExpense: (newExpense) {
          setState(() {
            _expenses.add(newExpense);
            _generateNewNotifications();
            _saveExpenses();
          });
        },
      ),
    );
  }

  void _saveExpenses() async {
    await StorageService.saveExpenses(_expenses);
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
            _generateNewNotifications();
            _saveBudgets();
          });
        },
      ),
    );
  }

  void _saveBudgets() async {
    await StorageService.saveBudgets(_budgets);
  }

  void _addNewGoal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => SavingsGoalDialog(
        onSaveGoal: (newGoal) {
          setState(() {
            _savingsGoals.add(newGoal);
            _saveGoals();
          });
        },
      ),
    );
  }

  void _navigateToSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => SearchExpensesScreen(
          expenses: _expenses,
          onDeleteExpense: (expenseId) {
            setState(() {
              _expenses.removeWhere((expense) => expense.id == expenseId);
              _generateNewNotifications();
              _saveExpenses();
            });
          },
        ),
      ),
    );
  }

  void _navigateToStatistics(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => StatisticsScreen(expenses: _expenses),
      ),
    );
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

  Future<bool> _onWillPop() async {
    if (_showNotificationsPanel) {
      setState(() {
        _showNotificationsPanel = false;
      });
      return false;
    }
    return true;
  }

  double get _budgetProgress {
    if (_totalBudget == 0) return 0.0;
    return _currentMonthSpending / _totalBudget;
  }

  Color get _budgetProgressColor {
    if (_totalBudget == 0) return Colors.grey;
    if (_budgetProgress >= 1.0) return Colors.red;
    if (_budgetProgress >= 0.8) return Colors.orange;
    return Colors.green;
  }

  String get _budgetStatusText {
    if (_totalBudget == 0) return 'No budget set';
    if (_remainingBudget >= 0) return '\$${_remainingBudget.toStringAsFixed(2)} remaining';
    return '\$${_remainingBudget.abs().toStringAsFixed(2)} over budget';
  }

  double get _currentMonthSpending {
    final now = DateTime.now();
    return _expenses
        .where((expense) => expense.date.month == now.month && expense.date.year == now.year)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  double get _totalBudget {
    final now = DateTime.now();
    return _budgets
        .where((budget) => budget.year == now.year && budget.month == now.month)
        .fold(0.0, (sum, budget) => sum + budget.amount);
  }

  double get _remainingBudget => _totalBudget - _currentMonthSpending;

  double get _savingsProgress => _savingsGoals.fold(0.0, (sum, goal) => sum + goal.currentAmount);

  double get _savingsTarget => _savingsGoals.fold(0.0, (sum, goal) => sum + goal.targetAmount);

  List<Expense> get _recentExpenses {
    final sortedExpenses = List<Expense>.from(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sortedExpenses.take(5).toList();
  }

  List<SavingsGoal> get _activeGoals => _savingsGoals
      .where((goal) => goal.currentAmount < goal.targetAmount)
      .toList();

  int get _unreadNotifications => _notifications.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_showNotificationsPanel) {
      return WillPopScope(
        onWillPop: _onWillPop,
        child: NotificationsPanel(
          notifications: _notifications,
          onMarkAsRead: _markNotificationAsRead,
          onDeleteNotification: _deleteNotification,
        ),
      );
    }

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

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              floating: true,
              snap: true,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Welcome Back! 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.blue.shade700, Colors.blue.shade400],
                    ),
                  ),
                ),
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications),
                      onPressed: _toggleNotificationsPanel,
                      tooltip: 'Notifications',
                    ),
                    if (_unreadNotifications > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            _unreadNotifications > 9 ? '9+' : _unreadNotifications.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            if (_totalBudget > 0)
              SliverToBoxAdapter(
                child: _buildBudgetProgressCard(isDarkMode),
              ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        _buildStatCard(
                          'Monthly Spending',
                          '\$${_currentMonthSpending.toStringAsFixed(2)}',
                          Icons.account_balance_wallet,
                          Colors.blue,
                          isDarkMode,
                        ),
                        _buildStatCard(
                          'Remaining Budget',
                          '\$${_remainingBudget.toStringAsFixed(2)}',
                          Icons.savings,
                          _remainingBudget >= 0 ? Colors.green : Colors.orange,
                          isDarkMode,
                        ),
                        _buildStatCard(
                          'Savings Progress',
                          '\$${_savingsProgress.toStringAsFixed(0)} / \$${_savingsTarget.toStringAsFixed(0)}',
                          Icons.flag,
                          Colors.purple,
                          isDarkMode,
                        ),
                        _buildStatCard(
                          'Active Goals',
                          _activeGoals.length.toString(),
                          Icons.track_changes,
                          Colors.amber,
                          isDarkMode,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    _buildQuickActions(isDarkMode),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            if (_recentExpenses.isNotEmpty)
              SliverToBoxAdapter(
                child: _buildSectionHeader('Recent Expenses', Icons.receipt, isDarkMode),
              ),

            if (_recentExpenses.isNotEmpty)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final expense = _recentExpenses[index];
                    return _buildExpenseItem(expense, isDarkMode);
                  },
                  childCount: _recentExpenses.length,
                ),
              ),

            if (_activeGoals.isNotEmpty)
              SliverToBoxAdapter(
                child: _buildSectionHeader('Active Goals 🎯', Icons.flag, isDarkMode),
              ),

            if (_activeGoals.isNotEmpty)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final goal = _activeGoals[index];
                    return _buildGoalItem(goal, isDarkMode);
                  },
                  childCount: _activeGoals.length,
                ),
              ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          onPressed: () => _addNewExpense(context),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildBudgetProgressCard(bool isDarkMode) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Monthly Budget Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _budgetProgressColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _budgetProgressColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    '${(_budgetProgress * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _budgetProgressColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: _budgetProgress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: isDarkMode ? Colors.grey[700] : Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(_budgetProgressColor),
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _budgetStatusText,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                Text(
                  '\$${_currentMonthSpending.toStringAsFixed(2)} / \$${_totalBudget.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
            if (_remainingBudget < 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.red.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, size: 16, color: Colors.red),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'You are over budget! Consider adjusting your spending.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, bool isDarkMode) {
    return Card(
      elevation: 2,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.start,
          children: [
            _buildActionButton('Add Expense', Icons.add, Colors.blue, () => _addNewExpense(context)),
            _buildActionButton('Set Budget', Icons.savings, Colors.green, () => _setupBudgets(context)),
            _buildActionButton('Add Goal', Icons.flag, Colors.purple, () => _addNewGoal(context)),
            _buildActionButton('Statistics', Icons.bar_chart, Colors.amber, () => _navigateToStatistics(context)),
            _buildActionButton('Search', Icons.search, Colors.orange, () => _navigateToSearch(context)),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72, // Fixed width for consistent sizing
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseItem(Expense expense, bool isDarkMode) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.receipt, color: Colors.blue, size: 20),
        ),
        title: Text(
          expense.title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${expense.category} • ${_formatDate(expense.date)}',
              style: TextStyle(
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            if (expense.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[800] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
                    width: 0.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.note_outlined,
                      size: 14,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        expense.notes,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        trailing: Text(
          '\$${expense.amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _buildGoalItem(SavingsGoal goal, bool isDarkMode) {
    final progress = goal.currentAmount / goal.targetAmount;
    final isCompleted = goal.currentAmount >= goal.targetAmount;
    final statusColor = isCompleted ? Colors.green : Colors.blue;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isCompleted ? Icons.flag : Icons.savings,
            color: statusColor,
            size: 20,
          ),
        ),
        title: Text(
          goal.title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Target: \$${goal.targetAmount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: isDarkMode ? Colors.grey[700] : Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                Text(
                  'Due: ${_formatDate(goal.targetDate)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${goal.currentAmount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            Text(
              'of \$${goal.targetAmount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 12,
                color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ],
        ),
        onTap: () => _showGoalOptions(context, goal),
        onLongPress: () => _showGoalOptions(context, goal),
      ),
    );
  }

  void _showGoalOptions(BuildContext context, SavingsGoal goal) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility, color: Colors.blue),
              title: const Text('View Details'),
              onTap: () {
                Navigator.pop(context);
                _showGoalDetails(context, goal);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.orange),
              title: const Text('Edit Goal'),
              onTap: () {
                Navigator.pop(context);
                _editGoal(context, goal);
              },
            ),
            ListTile(
              leading: const Icon(Icons.add, color: Colors.green),
              title: const Text('Add Funds'),
              onTap: () {
                Navigator.pop(context);
                _addFundsToGoal(context, goal);
              },
            ),
            if (goal.currentAmount < goal.targetAmount)
              ListTile(
                leading: const Icon(Icons.flag, color: Colors.purple),
                title: const Text('Mark as Completed'),
                onTap: () {
                  Navigator.pop(context);
                  _markGoalAsCompleted(context, goal);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Goal', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deleteGoal(context, goal);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalDetails(BuildContext context, SavingsGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(goal.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGoalDetailRow('Target Amount', '\$${goal.targetAmount.toStringAsFixed(2)}'),
              _buildGoalDetailRow('Current Amount', '\$${goal.currentAmount.toStringAsFixed(2)}'),
              _buildGoalDetailRow('Remaining', '\$${(goal.targetAmount - goal.currentAmount).toStringAsFixed(2)}'),
              _buildGoalDetailRow('Progress', '${((goal.currentAmount / goal.targetAmount) * 100).toStringAsFixed(1)}%'),
              _buildGoalDetailRow('Target Date', _formatDate(goal.targetDate)),
              _buildGoalDetailRow('Status', goal.currentAmount >= goal.targetAmount ? 'Completed' : 'In Progress'),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: goal.currentAmount / goal.targetAmount,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                    goal.currentAmount >= goal.targetAmount ? Colors.green : Colors.blue
                ),
                minHeight: 8,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addFundsToGoal(context, goal);
            },
            child: const Text('Add Funds'),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(value),
        ],
      ),
    );
  }

  void _editGoal(BuildContext context, SavingsGoal goal) {
    showDialog(
      context: context,
      builder: (ctx) => SavingsGoalDialog(
        onSaveGoal: (updatedGoal) {
          setState(() {
            final index = _savingsGoals.indexWhere((g) => g.id == goal.id);
            if (index != -1) {
              _savingsGoals[index] = updatedGoal;
              _saveGoals();
            }
          });
        },
        existingGoal: goal,
      ),
    );
  }

  void _addFundsToGoal(BuildContext context, SavingsGoal goal) {
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Funds to Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Goal: ${goal.title}'),
            const SizedBox(height: 16),
            TextFormField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: 'Amount to Add',
                prefixText: '\$',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0;
              if (amount > 0) {
                setState(() {
                  final index = _savingsGoals.indexWhere((g) => g.id == goal.id);
                  if (index != -1) {
                    _savingsGoals[index] = goal.copyWith(
                      currentAmount: goal.currentAmount + amount,
                    );
                    _saveGoals();
                  }
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Added \$${amount.toStringAsFixed(2)} to ${goal.title}'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Add Funds'),
          ),
        ],
      ),
    );
  }

  void _markGoalAsCompleted(BuildContext context, SavingsGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Completed?'),
        content: Text('Mark "${goal.title}" as completed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final index = _savingsGoals.indexWhere((g) => g.id == goal.id);
                if (index != -1) {
                  _savingsGoals[index] = goal.copyWith(
                    currentAmount: goal.targetAmount,
                  );
                  _saveGoals();
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${goal.title} marked as completed! 🎉'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Mark Completed'),
          ),
        ],
      ),
    );
  }

  void _deleteGoal(BuildContext context, SavingsGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Goal?'),
        content: Text('Are you sure you want to delete "${goal.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _savingsGoals.removeWhere((g) => g.id == goal.id);
                _saveGoals();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Deleted goal: ${goal.title}'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}