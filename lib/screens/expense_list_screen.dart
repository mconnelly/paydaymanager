import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/expense.dart';
import '../models/adhoc_transaction.dart';
import '../widgets/adhoc_transaction_dialog.dart';
import 'package:intl/intl.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: 'Add one-time expense',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const AdhocTransactionDialog(
                  initialType: TransactionType.expense,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add recurring expense',
            onPressed: () => Navigator.pushNamed(context, '/expense/edit'),
          ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, child) {
          final expenses = dataProvider.expenses;
          final currencySymbol = dataProvider.currencySymbol;
          
          if (expenses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.money_off_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No expenses added yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add your first expense',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }
          
          // Calculate total monthly expenses
          double totalMonthlyExpenses = 0;
          for (var expense in dataProvider.activeExpenses) {
            totalMonthlyExpenses += expense.amount;
          }
          
          return Column(
            children: [
              // Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.errorContainer,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Monthly Expenses',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '$currencySymbol${totalMonthlyExpenses.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),
              // Expense List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return _ExpenseCard(
                      expense: expense,
                      currencySymbol: currencySymbol,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/expense/edit',
                        arguments: expense,
                      ),
                      onToggleActive: () => dataProvider.toggleExpenseActive(expense.id),
                      onDelete: () => _showDeleteDialog(context, dataProvider, expense),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/expense/edit'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, DataProvider dataProvider, Expense expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Are you sure you want to delete "${expense.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              dataProvider.deleteExpense(expense.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}

// Content widget for use in bottom navigation
class ExpenseListContent extends StatelessWidget {
  const ExpenseListContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, dataProvider, child) {
        final expenses = dataProvider.expenses;
        final currencySymbol = dataProvider.currencySymbol;
        
        if (expenses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.money_off_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  'No expenses added yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + to add your first expense',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }
        
        // Calculate total monthly expenses
        double totalMonthlyExpenses = 0;
        for (var expense in dataProvider.activeExpenses) {
          totalMonthlyExpenses += expense.amount;
        }
        
        return Column(
          children: [
            // Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.errorContainer,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Monthly Expenses',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '$currencySymbol${totalMonthlyExpenses.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
            ),
            // Expense List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final expense = expenses[index];
                  return _ExpenseCard(
                    expense: expense,
                    currencySymbol: currencySymbol,
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/expense/edit',
                      arguments: expense,
                    ),
                    onToggleActive: () => dataProvider.toggleExpenseActive(expense.id),
                    onDelete: () => _showDeleteDialog(context, dataProvider, expense),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, DataProvider dataProvider, Expense expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Are you sure you want to delete "${expense.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              dataProvider.deleteExpense(expense.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final Expense expense;
  final String currencySymbol;
  final VoidCallback onTap;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const _ExpenseCard({
    required this.expense,
    required this.currencySymbol,
    required this.onTap,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final nextExpenseDate = context.read<DataProvider>().getNextExpenseDate(expense);
    final dateFormat = DateFormat('MMM dd');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: expense.isActive 
              ? Theme.of(context).colorScheme.errorContainer
              : Theme.of(context).colorScheme.surfaceVariant,
          child: Icon(
            Icons.money_off,
            color: expense.isActive 
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.outline,
          ),
        ),
        title: Text(
          expense.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: expense.isActive ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$currencySymbol${expense.amount.toStringAsFixed(2)} ${expense.schedule.displayName}'),
            if (expense.dayOfMonth != null)
              Text(
                'Day ${expense.dayOfMonth} of month',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (nextExpenseDate != null)
              Text(
                'Next: ${dateFormat.format(nextExpenseDate)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                expense.isActive ? Icons.pause : Icons.play_arrow,
                color: expense.isActive ? Colors.orange : Colors.green,
              ),
              onPressed: onToggleActive,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}