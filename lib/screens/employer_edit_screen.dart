import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/employer.dart';
import '../models/payment_schedule.dart';
import 'package:intl/intl.dart';

class EmployerEditScreen extends StatefulWidget {
  const EmployerEditScreen({super.key});

  @override
  State<EmployerEditScreen> createState() => _EmployerEditScreenState();
}

class _EmployerEditScreenState extends State<EmployerEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  
  PaymentSchedule _selectedSchedule = PaymentSchedule.monthly;
  int? _selectedDayOfWeek;
  int? _selectedDayOfMonth = 1;
  DateTime? _biweeklyStartDate;
  bool _isActive = true;
  
  Employer? _editingEmployer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Employer && _editingEmployer == null) {
      _editingEmployer = args;
      _nameController.text = args.name;
      _amountController.text = args.amount.toStringAsFixed(2);
      _selectedSchedule = args.schedule;
      _selectedDayOfWeek = args.dayOfWeek;
      _selectedDayOfMonth = args.dayOfMonth;
      _biweeklyStartDate = args.biweeklyStartDate;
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
      
      final employer = Employer(
        id: _editingEmployer?.id,
        name: _nameController.text.trim(),
        amount: double.parse(_amountController.text),
        schedule: _selectedSchedule,
        dayOfWeek: _selectedDayOfWeek,
        dayOfMonth: _selectedDayOfMonth,
        biweeklyStartDate: _biweeklyStartDate,
        isActive: _isActive,
        createdAt: _editingEmployer?.createdAt,
      );
      
      if (_editingEmployer == null) {
        dataProvider.addEmployer(employer);
      } else {
        dataProvider.updateEmployer(employer);
      }
      
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingEmployer != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Employer' : 'Add Employer'),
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
                labelText: 'Employer Name',
                hintText: 'e.g., Acme Corp',
                prefixIcon: Icon(Icons.business),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter employer name';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Amount Field
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Payment Amount',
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
            
            // Payment Schedule
            DropdownButtonFormField<PaymentSchedule>(
              value: _selectedSchedule,
              decoration: const InputDecoration(
                labelText: 'Payment Schedule',
                prefixIcon: Icon(Icons.schedule),
                border: OutlineInputBorder(),
              ),
              items: PaymentSchedule.values.map((schedule) {
                return DropdownMenuItem(
                  value: schedule,
                  child: Text(schedule.displayName),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSchedule = value!;
                  // Reset schedule-specific values
                  _selectedDayOfWeek = null;
                  _selectedDayOfMonth = 1;
                  _biweeklyStartDate = null;
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // Schedule-specific fields
            if (_selectedSchedule == PaymentSchedule.weekly) ...[
              DropdownButtonFormField<int>(
                value: _selectedDayOfWeek,
                decoration: const InputDecoration(
                  labelText: 'Day of Week',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Monday')),
                  DropdownMenuItem(value: 2, child: Text('Tuesday')),
                  DropdownMenuItem(value: 3, child: Text('Wednesday')),
                  DropdownMenuItem(value: 4, child: Text('Thursday')),
                  DropdownMenuItem(value: 5, child: Text('Friday')),
                  DropdownMenuItem(value: 6, child: Text('Saturday')),
                  DropdownMenuItem(value: 0, child: Text('Sunday')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedDayOfWeek = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a day';
                  }
                  return null;
                },
              ),
            ] else if (_selectedSchedule == PaymentSchedule.biweekly) ...[
              ListTile(
                title: const Text('Start Date'),
                subtitle: Text(
                  _biweeklyStartDate == null
                      ? 'Select biweekly cycle start date'
                      : DateFormat('MMM dd, yyyy').format(_biweeklyStartDate!),
                ),
                leading: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _biweeklyStartDate ?? DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() {
                      _biweeklyStartDate = date;
                    });
                  }
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: _biweeklyStartDate == null 
                        ? Colors.red 
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
            ] else if (_selectedSchedule == PaymentSchedule.monthly) ...[
              DropdownButtonFormField<int>(
                value: _selectedDayOfMonth,
                decoration: const InputDecoration(
                  labelText: 'Day of Month',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                items: List.generate(31, (index) {
                  final day = index + 1;
                  return DropdownMenuItem(
                    value: day,
                    child: Text(day.toString()),
                  );
                }),
                onChanged: (value) {
                  setState(() {
                    _selectedDayOfMonth = value;
                  });
                },
              ),
            ],
            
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
            ),
            
            const SizedBox(height: 24),
            
            // Save Button
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: Text(
                isEditing ? 'Update Employer' : 'Add Employer',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}