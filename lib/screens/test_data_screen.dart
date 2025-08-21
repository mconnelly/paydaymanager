import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../utils/test_data_generator.dart';

class TestDataScreen extends StatelessWidget {
  const TestDataScreen({super.key});

  void _loadScenario(BuildContext context, TestScenario scenario) async {
    final dataProvider = context.read<DataProvider>();
    
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Loading test scenario...'),
          ],
        ),
      ),
    );

    try {
      // Clear existing data
      final employersCopy = List.from(dataProvider.employers);
      for (var employer in employersCopy) {
        await dataProvider.deleteEmployer(employer.id);
      }
      
      final expensesCopy = List.from(dataProvider.expenses);
      for (var expense in expensesCopy) {
        await dataProvider.deleteExpense(expense.id);
      }
      
      final adhocCopy = List.from(dataProvider.adhocTransactions);
      for (var transaction in adhocCopy) {
        await dataProvider.deleteAdhocTransaction(transaction.id);
      }

      // Load new test data
      for (var employer in scenario.employers) {
        await dataProvider.addEmployer(employer);
      }
      
      for (var expense in scenario.expenses) {
        await dataProvider.addExpense(expense);
      }
      
      for (var transaction in scenario.adhocTransactions) {
        await dataProvider.addAdhocTransaction(transaction);
      }
      
      // Set scenario settings
      await dataProvider.setOpeningBalance(scenario.openingBalance);
      await dataProvider.setOverdraftLimit(scenario.overdraftLimit);
      await dataProvider.setOverdraftAnnualInterestRate(scenario.overdraftAnnualInterest);
      
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Loaded: ${scenario.name}'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Go back to main screen
      Navigator.of(context).pop();
    } catch (e) {
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading scenario: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scenarios = [
      TestDataGenerator.generateManyIncomesOneExpense(),
      TestDataGenerator.generateManyExpensesOneIncome(),
      TestDataGenerator.generateBalancedStreams(),
      TestDataGenerator.generateAdhocHeavy(),
      TestDataGenerator.generateClearData(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Scenarios'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.amber.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.amber),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Warning',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Loading a test scenario will replace all existing data. This action cannot be undone.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...scenarios.map((scenario) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(
                  scenario.name == 'Clear Data' ? Icons.clear : Icons.science,
                  color: Colors.white,
                ),
                backgroundColor: scenario.name == 'Clear Data' 
                    ? Colors.red 
                    : Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                scenario.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(scenario.description),
                  const SizedBox(height: 8),
                  if (scenario.name != 'Clear Data') ...[
                    Wrap(
                      spacing: 8,
                      children: [
                        Chip(
                          label: Text(
                            '${scenario.employers.length} Income${scenario.employers.length != 1 ? 's' : ''}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: Colors.green.shade100,
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(
                            '${scenario.expenses.length} Expense${scenario.expenses.length != 1 ? 's' : ''}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: Colors.red.shade100,
                          visualDensity: VisualDensity.compact,
                        ),
                        if (scenario.adhocTransactions.isNotEmpty)
                          Chip(
                            label: Text(
                              '${scenario.adhocTransactions.length} Adhoc',
                              style: const TextStyle(fontSize: 11),
                            ),
                            backgroundColor: Colors.blue.shade100,
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Balance: \$${scenario.openingBalance.toStringAsFixed(0)} | '
                      'Overdraft: \$${scenario.overdraftLimit.toStringAsFixed(0)} | '
                      'APR: ${scenario.overdraftAnnualInterest}%',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ],
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: () => _loadScenario(context, scenario),
                color: scenario.name == 'Clear Data' ? Colors.red : null,
              ),
              isThreeLine: true,
            ),
          )).toList(),
        ],
      ),
    );
  }
}