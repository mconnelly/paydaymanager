import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../widgets/menu_button.dart';
import '../widgets/depletion_warning.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load data when screen initializes
    Future.microtask(() {
      context.read<DataProvider>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PayDay Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, child) {
          final currencySymbol = dataProvider.currencySymbol;
          final balance = dataProvider.openingBalance;
          final employersCount = dataProvider.activeEmployers.length;
          final expensesCount = dataProvider.activeExpenses.length;
          final hasWarning = dataProvider.hasDepletionWarning();
          final depletionDate = dataProvider.getFirstDepletionDate();
          
          // Generate forecast for summary
          final forecast = dataProvider.generateForecast();
          double totalIncome = 0;
          double totalExpenses = 0;
          double projectedBalance = balance;
          String forecastPeriod = '';
          
          if (forecast.isNotEmpty) {
            totalIncome = forecast.fold<double>(0, (sum, entry) => sum + entry.income);
            totalExpenses = forecast.fold<double>(0, (sum, entry) => sum + entry.expenses);
            projectedBalance = forecast.last.balance;
            final startDate = DateFormat('MMM d').format(forecast.first.date);
            final endDate = DateFormat('MMM d').format(forecast.last.date);
            forecastPeriod = '$startDate - $endDate';
          }
          
          final netChange = projectedBalance - balance;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Enhanced Balance Card with Summary
                Card(
                  elevation: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).colorScheme.surface,
                          Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          'Current Balance',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$currencySymbol${balance.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: balance >= 0 ? 
                              Theme.of(context).colorScheme.primary : 
                              Theme.of(context).colorScheme.error,
                          ),
                        ),
                        if (forecast.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 12),
                          
                          // Forecast Period
                          Text(
                            'Next ${dataProvider.forecastDays} Days Forecast',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            forecastPeriod,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          
                          // Income and Expenses Summary
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Icon(Icons.arrow_downward, color: Colors.green, size: 20),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Income',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    '$currencySymbol${totalIncome.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Icon(Icons.arrow_upward, color: Colors.red, size: 20),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Expenses',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  Text(
                                    '$currencySymbol${totalExpenses.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          
                          // Projected Balance
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: netChange >= 0 
                                ? Colors.green.withOpacity(0.1)
                                : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: netChange >= 0 
                                  ? Colors.green.withOpacity(0.3)
                                  : Colors.orange.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  netChange > 0 ? Icons.trending_up 
                                    : netChange < 0 ? Icons.trending_down 
                                    : Icons.trending_flat,
                                  color: netChange >= 0 ? Colors.green : Colors.orange,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Projected: $currencySymbol${projectedBalance.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: netChange >= 0 ? Colors.green : Colors.orange,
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
                ),
                
                const SizedBox(height: 16),
                
                // Depletion Warning
                if (hasWarning && depletionDate != null)
                  DepletionWarning(depletionDate: depletionDate),
                
                if (hasWarning) const SizedBox(height: 16),
                
                // Quick Stats
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(
                                Icons.work,
                                size: 32,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$employersCount',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              Text(
                                'Active Employers',
                                style: Theme.of(context).textTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(
                                Icons.money_off,
                                size: 32,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$expensesCount',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              Text(
                                'Active Expenses',
                                style: Theme.of(context).textTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Menu Grid
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    MenuButton(
                      icon: Icons.work,
                      title: 'Employers',
                      subtitle: 'Manage income sources',
                      color: Colors.blue,
                      onTap: () => Navigator.pushNamed(context, '/employers'),
                    ),
                    MenuButton(
                      icon: Icons.money_off,
                      title: 'Expenses',
                      subtitle: 'Manage recurring costs',
                      color: Colors.red,
                      onTap: () => Navigator.pushNamed(context, '/expenses'),
                    ),
                    MenuButton(
                      icon: Icons.show_chart,
                      title: 'Graph',
                      subtitle: 'Visualize cash flow',
                      color: Colors.teal,
                      onTap: () => Navigator.pushNamed(context, '/forecast'),
                    ),
                    MenuButton(
                      icon: Icons.settings,
                      title: 'Settings',
                      subtitle: 'App preferences',
                      color: Colors.grey,
                      onTap: () => Navigator.pushNamed(context, '/settings'),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Removed premium upgrade card - all features are now standard
              ],
            ),
          );
        },
      ),
    );
  }
}