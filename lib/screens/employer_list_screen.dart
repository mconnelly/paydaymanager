import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/employer.dart';
import '../models/adhoc_transaction.dart';
import '../widgets/adhoc_transaction_dialog.dart';
import 'package:intl/intl.dart';

class EmployerListScreen extends StatelessWidget {
  const EmployerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add one-time payment',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const AdhocTransactionDialog(
                  initialType: TransactionType.income,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add employer',
            onPressed: () => Navigator.pushNamed(context, '/employer/edit'),
          ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, child) {
          final employers = dataProvider.employers;
          final currencySymbol = dataProvider.currencySymbol;
          
          if (employers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.work_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No employers added yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add your first income source',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: employers.length,
            itemBuilder: (context, index) {
              final employer = employers[index];
              return _EmployerCard(
                employer: employer,
                currencySymbol: currencySymbol,
                onTap: () => Navigator.pushNamed(
                  context,
                  '/employer/edit',
                  arguments: employer,
                ),
                onToggleActive: () => dataProvider.toggleEmployerActive(employer.id),
                onDelete: () => _showDeleteDialog(context, dataProvider, employer),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/employer/edit'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, DataProvider dataProvider, Employer employer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employer'),
        content: Text('Are you sure you want to delete "${employer.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              dataProvider.deleteEmployer(employer.id);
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
class EmployerListContent extends StatelessWidget {
  const EmployerListContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, dataProvider, child) {
        final employers = dataProvider.employers;
        final currencySymbol = dataProvider.currencySymbol;
        
        if (employers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.work_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  'No income sources added yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + to add your first income source',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: employers.length,
          itemBuilder: (context, index) {
            final employer = employers[index];
            return _EmployerCard(
              employer: employer,
              currencySymbol: currencySymbol,
              onTap: () => Navigator.pushNamed(
                context,
                '/employer/edit',
                arguments: employer,
              ),
              onToggleActive: () => dataProvider.toggleEmployerActive(employer.id),
              onDelete: () => _showDeleteDialog(context, dataProvider, employer),
            );
          },
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context, DataProvider dataProvider, Employer employer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Income Source'),
        content: Text('Are you sure you want to delete "${employer.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              dataProvider.deleteEmployer(employer.id);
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

class _EmployerCard extends StatelessWidget {
  final Employer employer;
  final String currencySymbol;
  final VoidCallback onTap;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const _EmployerCard({
    required this.employer,
    required this.currencySymbol,
    required this.onTap,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final nextPayment = context.read<DataProvider>().getNextPaymentDate(employer);
    final dateFormat = DateFormat('MMM dd');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: employer.isActive 
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceVariant,
          child: Icon(
            Icons.work,
            color: employer.isActive 
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
        ),
        title: Text(
          employer.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: employer.isActive ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$currencySymbol${employer.amount.toStringAsFixed(2)} ${employer.schedule.displayName}'),
            if (nextPayment != null)
              Text(
                'Next: ${dateFormat.format(nextPayment)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                employer.isActive ? Icons.pause : Icons.play_arrow,
                color: employer.isActive ? Colors.orange : Colors.green,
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