import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _balanceController = TextEditingController();
  final _overdraftLimitController = TextEditingController();
  final _overdraftInterestController = TextEditingController();
  String _selectedCurrency = '\$';
  double _forecastDays = 30;
  bool _isEditingBalance = false;
  bool _isEditingOverdraftLimit = false;
  bool _isEditingOverdraftInterest = false;

  final List<String> _currencies = [
    '\$', '€', '£', '¥', '₹', '₽', 'R\$', 'C\$', 'A\$', '₩', '₪', '₴', '₦'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  void _loadSettings() {
    final dataProvider = context.read<DataProvider>();
    _balanceController.text = dataProvider.openingBalance.toStringAsFixed(2);
    _overdraftLimitController.text = dataProvider.overdraftLimit.toStringAsFixed(2);
    _overdraftInterestController.text = dataProvider.overdraftAnnualInterestRate.toStringAsFixed(2);
    _selectedCurrency = dataProvider.currencySymbol;
    _forecastDays = dataProvider.forecastDays.toDouble();
    setState(() {});
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _overdraftLimitController.dispose();
    _overdraftInterestController.dispose();
    super.dispose();
  }

  void _saveOpeningBalance() {
    final balance = double.tryParse(_balanceController.text) ?? 0.0;
    context.read<DataProvider>().setOpeningBalance(balance);
    setState(() {
      _isEditingBalance = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening balance updated')),
    );
  }

  void _saveOverdraftLimit() {
    final limit = double.tryParse(_overdraftLimitController.text) ?? 0.0;
    context.read<DataProvider>().setOverdraftLimit(limit);
    setState(() {
      _isEditingOverdraftLimit = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Overdraft limit updated')),
    );
  }

  void _saveOverdraftInterest() {
    final rate = double.tryParse(_overdraftInterestController.text) ?? 0.0;
    context.read<DataProvider>().setOverdraftAnnualInterestRate(rate);
    setState(() {
      _isEditingOverdraftInterest = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Interest rate updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Opening Balance Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.account_balance,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Opening Balance',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_isEditingBalance) ...[
                        TextFormField(
                          controller: _balanceController,
                          decoration: InputDecoration(
                            labelText: 'Current Balance',
                            prefixText: _selectedCurrency,
                            border: const OutlineInputBorder(),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check),
                                  color: Colors.green,
                                  onPressed: _saveOpeningBalance,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  color: Colors.red,
                                  onPressed: () {
                                    setState(() {
                                      _isEditingBalance = false;
                                      _balanceController.text = 
                                          dataProvider.openingBalance.toStringAsFixed(2);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                          ],
                          autofocus: true,
                        ),
                      ] else ...[
                        ListTile(
                          title: const Text('Current Balance'),
                          subtitle: Text(
                            '$_selectedCurrency${dataProvider.openingBalance.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: dataProvider.openingBalance >= 0 
                                  ? Colors.green 
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              setState(() {
                                _isEditingBalance = true;
                              });
                            },
                          ),
                        ),
                      ],
                      const Divider(),
                      Text(
                        'This is your current account balance used as the starting point for forecasts.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Overdraft Settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.credit_card,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Overdraft Settings',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Overdraft Limit
                      if (_isEditingOverdraftLimit) ...[
                        TextFormField(
                          controller: _overdraftLimitController,
                          decoration: InputDecoration(
                            labelText: 'Overdraft Limit',
                            prefixText: _selectedCurrency,
                            helperText: 'Maximum negative balance allowed',
                            border: const OutlineInputBorder(),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check),
                                  color: Colors.green,
                                  onPressed: _saveOverdraftLimit,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  color: Colors.red,
                                  onPressed: () {
                                    setState(() {
                                      _isEditingOverdraftLimit = false;
                                      _overdraftLimitController.text = 
                                          dataProvider.overdraftLimit.toStringAsFixed(2);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                          ],
                          autofocus: true,
                        ),
                      ] else ...[
                        ListTile(
                          title: const Text('Overdraft Limit'),
                          subtitle: Text(
                            '$_selectedCurrency${dataProvider.overdraftLimit.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: dataProvider.overdraftLimit > 0 
                                  ? Colors.orange 
                                  : Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              setState(() {
                                _isEditingOverdraftLimit = true;
                              });
                            },
                          ),
                        ),
                      ],
                      const Divider(),
                      // Annual Interest Rate
                      if (_isEditingOverdraftInterest) ...[
                        TextFormField(
                          controller: _overdraftInterestController,
                          decoration: InputDecoration(
                            labelText: 'Annual Interest Rate (%)',
                            helperText: 'Enter your overdraft APR or annual rate',
                            border: const OutlineInputBorder(),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check),
                                  color: Colors.green,
                                  onPressed: _saveOverdraftInterest,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  color: Colors.red,
                                  onPressed: () {
                                    setState(() {
                                      _isEditingOverdraftInterest = false;
                                      _overdraftInterestController.text = 
                                          dataProvider.overdraftAnnualInterestRate.toStringAsFixed(2);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                          ],
                          autofocus: true,
                        ),
                      ] else ...[
                        ListTile(
                          title: const Text('Annual Interest Rate'),
                          subtitle: Text(
                            '${dataProvider.overdraftAnnualInterestRate.toStringAsFixed(2)}% APR',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: dataProvider.overdraftAnnualInterestRate > 0 
                                  ? Colors.orange 
                                  : Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              setState(() {
                                _isEditingOverdraftInterest = true;
                              });
                            },
                          ),
                        ),
                      ],
                      const Divider(),
                      Text(
                        'Enter your overdraft annual interest rate (APR/AER). This is the yearly rate charged by your bank for overdraft usage. Daily interest is calculated as the annual rate divided by 365 days.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Currency Settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.attach_money,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Currency',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _currencies.map((currency) {
                          final isSelected = currency == _selectedCurrency;
                          return ChoiceChip(
                            label: Text(
                              currency,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _selectedCurrency = currency;
                                });
                                dataProvider.setCurrencySymbol(currency);
                              }
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Forecast Period Settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Forecast Period',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${_forecastDays.toInt()} days',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Slider(
                        value: _forecastDays,
                        min: 7,
                        max: 365, // 365 days as standard for all users
                        divisions: 358,
                        label: '${_forecastDays.toInt()} days',
                        onChanged: (value) {
                          setState(() {
                            _forecastDays = value;
                          });
                          dataProvider.setForecastDays(value.toInt());
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // About Section
              Card(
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
                            'About',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        title: const Text('Version'),
                        subtitle: const Text('1.0.0'),
                        dense: true,
                      ),
                      ListTile(
                        title: const Text('Developer'),
                        subtitle: const Text('PayDay Manager Team'),
                        dense: true,
                      ),
                      // Removed restore purchases - no longer needed
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}