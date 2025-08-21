import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';

class SettingsContent extends StatefulWidget {
  const SettingsContent({super.key});

  @override
  State<SettingsContent> createState() => _SettingsContentState();
}

class _SettingsContentState extends State<SettingsContent> {
  late TextEditingController _balanceController;
  late TextEditingController _currencyController;
  late double _forecastDays;

  @override
  void initState() {
    super.initState();
    final dataProvider = context.read<DataProvider>();
    _balanceController = TextEditingController(
      text: dataProvider.openingBalance.toStringAsFixed(2),
    );
    _currencyController = TextEditingController(
      text: dataProvider.currencySymbol,
    );
    _forecastDays = dataProvider.forecastDays.toDouble();
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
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
                          Icons.account_balance_wallet,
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
                    TextField(
                      controller: _balanceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Current Balance',
                        prefixText: dataProvider.currencySymbol,
                        border: const OutlineInputBorder(),
                        helperText: 'Enter your current account balance',
                      ),
                      onChanged: (value) {
                        final balance = double.tryParse(value) ?? 0.0;
                        dataProvider.setOpeningBalance(balance);
                      },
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
                    TextField(
                      controller: _currencyController,
                      decoration: const InputDecoration(
                        labelText: 'Currency Symbol',
                        border: OutlineInputBorder(),
                        helperText: 'E.g., \$, £, €, ₹',
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          dataProvider.setCurrencySymbol(value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Forecast Settings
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
    );
  }
}