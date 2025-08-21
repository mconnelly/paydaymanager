import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/expense.dart';
import '../models/payment_schedule.dart';

class ExpenseEditScreen extends StatefulWidget {
  const ExpenseEditScreen({super.key});

  @override
  State<ExpenseEditScreen> createState() => _ExpenseEditScreenState();
}

class _ExpenseEditScreenState extends State<ExpenseEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  
  PaymentSchedule _selectedSchedule = PaymentSchedule.monthly;
  int? _selectedDayOfMonth = 1;
  bool _isActive = true;
  
  Expense? _editingExpense;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Expense && _editingExpense == null) {
      _editingExpense = args;
      _nameController.text = args.name;
      _amountController.text = args.amount.toStringAsFixed(2);
      _selectedSchedule = args.schedule;
      _selectedDayOfMonth = args.dayOfMonth;
      _isActive = args.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final dataProvider = context.read<DataProvider>();
      
      final expense = Expense(
        id: _editingExpense?.id,
        name: _nameController.text.trim(),
        amount: double.parse(_amountController.text),
        schedule: _selectedSchedule,
        dayOfMonth: _selectedDayOfMonth,
        isActive: _isActive,
        createdAt: _editingExpense?.createdAt,
      );
      
      if (_editingExpense == null) {
        dataProvider.addExpense(expense);
      } else {
        dataProvider.updateExpense(expense);
      }
      
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingExpense != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'Add Expense'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name Field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Expense Name',
                hintText: 'e.g., Rent, Utilities, Insurance',
                prefixIcon: Icon(Icons.receipt_long),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter expense name';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Amount Field
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Expense Amount',
                hintText: '0.00',
                prefixIcon: const Icon(Icons.payments),
                prefixText: context.watch<DataProvider>().currencySymbol,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter amount';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount <= 0) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Payment Schedule (Currently only monthly for expenses)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule),
                        const SizedBox(width: 8),
                        Text(
                          'Payment Schedule',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Monthly (Fixed)',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Expenses are currently limited to monthly schedule',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Day of Month
            DropdownButtonFormField<int>(
              value: _selectedDayOfMonth,
              decoration: const InputDecoration(
                labelText: 'Day of Month',
                helperText: 'When is this expense due each month?',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              items: List.generate(31, (index) {
                final day = index + 1;
                String suffix = 'th';
                if (day == 1 || day == 21 || day == 31) suffix = 'st';
                else if (day == 2 || day == 22) suffix = 'nd';
                else if (day == 3 || day == 23) suffix = 'rd';
                
                return DropdownMenuItem(
                  value: day,
                  child: Text('$day$suffix of each month'),
                );
              }),
              onChanged: (value) {
                setState(() {
                  _selectedDayOfMonth = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a day';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Active Switch
            SwitchListTile(
              title: const Text('Active'),
              subtitle: const Text('Include in forecast calculations'),
              value: _isActive,
              onChanged: (value) {
                setState(() {
                  _isActive = value;
                });
              },
              secondary: Icon(
                _isActive ? Icons.check_circle : Icons.cancel,
                color: _isActive ? Colors.green : Colors.grey,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Info Card
            Card(
              color: Theme.of(context).colorScheme.surfaceVariant,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Tip',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'For expenses due on the 31st, the app will automatically adjust for months with fewer days.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Save Button
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: Text(
                isEditing ? 'Update Expense' : 'Add Expense',
                style: const TextStyle(fontSize: 16),
              ),
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}