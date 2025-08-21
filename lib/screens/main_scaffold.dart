import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../widgets/adhoc_transaction_dialog.dart';
import 'employer_list_screen.dart';
import 'expense_list_screen.dart';
import 'forecast_content.dart';
import 'settings_screen.dart';
import 'test_data_screen.dart';
import '../models/adhoc_transaction.dart';
import 'package:intl/intl.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;
  
  // Define the screens for navigation (excluding adhoc which is at index 2)
  late final List<Widget> _screens = [
    const HomeContent(),        // index 0
    const EmployerListContent(), // index 1
    const ExpenseListContent(),  // index 3 (skip 2 for adhoc)
    const ForecastContent(),     // index 4
  ];
  
  // Helper to map navigation index to screen index
  int _getScreenIndex(int navIndex) {
    if (navIndex < 2) return navIndex;  // Home (0) and Income (1)
    if (navIndex > 2) return navIndex - 1;  // Expenses (3->2), Forecast (4->3)
    return 0; // Fallback for adhoc button (2)
  }
  
  final List<String> _titles = [
    'PayDay Manager',
    'Income',
    '',
    'Expenses',
    'Forecast',
  ];

  @override
  void initState() {
    super.initState();
    // Load data when app starts
    Future.microtask(() {
      context.read<DataProvider>().loadData();
    });
  }

  void _onItemTapped(int index) {
    if (index == 2) { // Adhoc transaction button
      _showAdhocTransactionDialog();
      // Don't change selected index for adhoc button
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _showAdhocTransactionDialog() {
    showDialog(
      context: context,
      builder: (context) => const AdhocTransactionDialog(
        initialType: TransactionType.income,
      ),
    );
  }
  
  List<Widget> _buildAppBarActions() {
    List<Widget> actions = [];
    
    // Add specific actions based on current screen
    switch (_selectedIndex) {
      case 1: // Income
        actions.add(
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add employer',
            onPressed: () => Navigator.pushNamed(context, '/employer/edit'),
          ),
        );
        break;
      case 3: // Expenses (index 3 now because of adhoc button at index 2)
        actions.add(
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add expense',
            onPressed: () => Navigator.pushNamed(context, '/expense/edit'),
          ),
        );
        break;
    }
    
    // Always add the menu button
    actions.add(
      PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert),
        onSelected: (value) {
          if (value == 'settings') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            );
          } else if (value == 'about') {
            showAboutDialog(
              context: context,
              applicationName: 'PayDay Manager',
              applicationVersion: '1.0.0',
              applicationIcon: Icon(
                Icons.account_balance_wallet,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          } else if (value == 'test_data') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TestDataScreen()),
            );
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'settings',
            child: Row(
              children: [
                Icon(Icons.settings),
                SizedBox(width: 8),
                Text('Settings'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'test_data',
            child: Row(
              children: [
                Icon(Icons.science),
                SizedBox(width: 8),
                Text('Test Scenarios'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'about',
            child: Row(
              children: [
                Icon(Icons.info_outline),
                SizedBox(width: 8),
                Text('About'),
              ],
            ),
          ),
        ],
      ),
    );
    
    return actions;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: _selectedIndex != 2 ? AppBar(
        title: Text(_titles[_selectedIndex]),
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        actions: _buildAppBarActions(),
      ) : null,
      body: IndexedStack(
        index: _getScreenIndex(_selectedIndex),
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex > 4 ? 0 : _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurfaceVariant,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: 'Income',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_vert),
            label: 'Quick',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Forecast',
          ),
        ],
      ),
    );
  }

}

// Home content without scaffold wrapper
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final List<int> _dayOptions = [30, 60, 90, 180, 365];
  late int _selectedDays;
  
  @override
  void initState() {
    super.initState();
    // Initialize with the value from settings
    _selectedDays = context.read<DataProvider>().forecastDays;
    // Make sure it's one of our options, otherwise default to 30
    if (!_dayOptions.contains(_selectedDays)) {
      _selectedDays = 30;
    }
  }
  
  void _cycleDays() {
    setState(() {
      int currentIndex = _dayOptions.indexOf(_selectedDays);
      _selectedDays = _dayOptions[(currentIndex + 1) % _dayOptions.length];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, dataProvider, child) {
        final currencySymbol = dataProvider.currencySymbol;
        final balance = dataProvider.openingBalance;
        final employersCount = dataProvider.activeEmployers.length;
        final expensesCount = dataProvider.activeExpenses.length;
        final hasDepletionWarning = dataProvider.hasDepletionWarning();
        final depletionDate = dataProvider.getFirstDepletionDate();
        final hasOverdraftWarning = dataProvider.hasOverdraftWarning();
        final overdraftDate = dataProvider.getFirstOverdraftDate();
        final overdraftLimit = dataProvider.overdraftLimit;
        
        // Generate forecast for summary
        final forecast = dataProvider.generateForecast();
        double totalIncome = 0;
        double totalExpenses = 0;
        double projectedBalance = balance;
        
        if (forecast.isNotEmpty) {
          // Calculate for selected days
          final selectedForecast = forecast.take(_selectedDays).toList();
          totalIncome = selectedForecast.fold<double>(0, (sum, entry) => sum + entry.income);
          totalExpenses = selectedForecast.fold<double>(0, (sum, entry) => sum + entry.expenses);
          projectedBalance = selectedForecast.isNotEmpty ? selectedForecast.last.balance : balance;
        }
        
        final netChange = projectedBalance - balance;
        final accumulatedInterest = dataProvider.calculateAccumulatedInterest(customDays: _selectedDays);
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Balance Overview Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'Current Balance',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$currencySymbol${balance.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: balance >= 0 
                            ? Theme.of(context).colorScheme.primary
                            : balance >= -overdraftLimit
                              ? Colors.orange
                              : Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Warning Cards (separate from balance)
              if (hasDepletionWarning) ...[
                const SizedBox(height: 12),
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Theme.of(context).colorScheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                overdraftLimit > 0 ? 'Overdraft Limit Exceeded' : 'Balance Depletion',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                depletionDate != null 
                                  ? DateFormat('dd/MM/yyyy').format(depletionDate)
                                  : "Date unknown",
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else if (hasOverdraftWarning) ...[
                const SizedBox(height: 12),
                Card(
                  color: Colors.orange.shade50,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.credit_card,
                          color: Colors.orange.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Using Overdraft',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Colors.orange.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                overdraftDate != null 
                                  ? 'From ${DateFormat('dd/MM/yyyy').format(overdraftDate)}'
                                  : "Date unknown",
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.orange.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Period selector and Summary Cards
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Showing $_selectedDays days',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(tap cards to change)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _cycleDays,
                      borderRadius: BorderRadius.circular(12),
                      child: Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.arrow_upward,
                                    color: Colors.green,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Income ($_selectedDays' 'd)',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.touch_app,
                                    size: 14,
                                    color: Theme.of(context).colorScheme.outline,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$currencySymbol${totalIncome.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      onTap: _cycleDays,
                      borderRadius: BorderRadius.circular(12),
                      child: Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.arrow_downward,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Expenses ($_selectedDays' 'd)',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.touch_app,
                                    size: 14,
                                    color: Theme.of(context).colorScheme.outline,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$currencySymbol${totalExpenses.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Net Change Card
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Net Change (${_selectedDays}d)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${netChange >= 0 ? '+' : ''}$currencySymbol${netChange.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: netChange >= 0 ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Projected (${_selectedDays}d)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$currencySymbol${projectedBalance.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: projectedBalance >= 0 ? 
                                Theme.of(context).colorScheme.primary : 
                                Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              // Overdraft Interest Card (show only if there's interest)
              if (accumulatedInterest > 0) ...[
                const SizedBox(height: 12),
                Card(
                  color: Colors.amber.shade50,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.percent,
                          color: Colors.amber.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Overdraft Interest (${_selectedDays}d)',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Colors.amber.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$currencySymbol${accumulatedInterest.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade900,
                                ),
                              ),
                              Text(
                                'Annual rate: ${dataProvider.overdraftAnnualInterestRate.toStringAsFixed(2)}% APR',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              const SizedBox(height: 16),
              
              // Quick Stats
              Row(
                children: [
                  Expanded(
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.business_center,
                                color: Colors.green.shade700,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$employersCount',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Income\nSources',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.receipt_long,
                                color: Colors.red.shade700,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$expensesCount',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Expenses',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
            ],
          ),
        );
      },
    );
  }
}