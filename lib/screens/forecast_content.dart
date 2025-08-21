import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_provider.dart';
import '../models/forecast_entry.dart';

enum ChartType { line, bar, stacked }

class ForecastContent extends StatefulWidget {
  const ForecastContent({super.key});

  @override
  State<ForecastContent> createState() => _ForecastContentState();
}

class _ForecastContentState extends State<ForecastContent> {
  bool _showChart = true;
  ChartType _chartType = ChartType.line;
  final List<int> _dayOptions = [30, 60, 90, 180, 365];
  late int _selectedDays;
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Initialize with 30 days or from settings
    _selectedDays = 30;
  }

  void _cycleDays() {
    setState(() {
      int currentIndex = _dayOptions.indexOf(_selectedDays);
      _selectedDays = _dayOptions[(currentIndex + 1) % _dayOptions.length];
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DataProvider>(
      builder: (context, dataProvider, child) {
        final forecast = dataProvider.generateForecast();
        final currencySymbol = dataProvider.currencySymbol;
        final forecastDays = dataProvider.forecastDays;
        
        if (forecast.isEmpty) {
          return const Center(
            child: Text('No forecast data available'),
          );
        }
        
        // Filter forecast based on selected days
        final filteredForecast = forecast.take(_selectedDays).toList();
        
        return Column(
          children: [
            // Control buttons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Period selector button
                  ActionChip(
                    avatar: Icon(Icons.calendar_today, size: 18),
                    label: Text('$_selectedDays days'),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    onPressed: _cycleDays,
                  ),
                  // Chart/List Toggle
                  ActionChip(
                    avatar: Icon(_showChart ? Icons.list : Icons.show_chart, size: 18),
                    label: Text(_showChart ? 'Show List' : 'Show Chart'),
                    onPressed: () {
                      setState(() {
                        _showChart = !_showChart;
                      });
                    },
                  ),
                  // Chart Type Selector (only when chart is shown)
                  if (_showChart)
                    ActionChip(
                      avatar: Icon(
                        _chartType == ChartType.line ? Icons.show_chart :
                        _chartType == ChartType.bar ? Icons.bar_chart :
                        Icons.stacked_bar_chart,
                        size: 18
                      ),
                      label: Text(
                        _chartType == ChartType.line ? 'Line' :
                        _chartType == ChartType.bar ? 'Bar' : 'Stacked'
                      ),
                      onPressed: () {
                        setState(() {
                          if (_chartType == ChartType.line) {
                            _chartType = ChartType.bar;
                          } else if (_chartType == ChartType.bar) {
                            _chartType = ChartType.stacked;
                          } else {
                            _chartType = ChartType.line;
                          }
                        });
                      },
                    ),
                ],
              ),
            ),
            
            // Chart or List View
            Expanded(
              child: _showChart
                  ? _buildChartViewWithType(filteredForecast, currencySymbol, _chartType)
                  : _buildListView(filteredForecast, currencySymbol),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChartViewWithType(List<ForecastEntry> forecast, String currencySymbol, ChartType type) {
    switch (type) {
      case ChartType.line:
        return _buildLineChart(forecast, currencySymbol);
      case ChartType.bar:
        return _buildBarChart(forecast, currencySymbol);
      case ChartType.stacked:
        return _buildStackedChart(forecast, currencySymbol);
    }
  }

  Widget _buildLineChart(List<ForecastEntry> forecast, String currencySymbol) {
    if (forecast.isEmpty) return const Center(child: Text('No data'));
    
    final minBalance = forecast.map((e) => e.balance).reduce((a, b) => a < b ? a : b);
    final maxBalance = forecast.map((e) => e.balance).reduce((a, b) => a > b ? a : b);
    final range = maxBalance - minBalance;
    final padding = range * 0.1;
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: LineChart(
        LineChartData(
          minY: minBalance - padding,
          maxY: maxBalance + padding,
          lineBarsData: [
            LineChartBarData(
              spots: forecast.asMap().entries.map((entry) {
                return FlSpot(entry.key.toDouble(), entry.value.balance);
              }).toList(),
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 3,
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              ),
              dotData: FlDotData(show: forecast.length <= 30),
            ),
          ],
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '$currencySymbol${value.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: forecast.length > 30 ? forecast.length / 6 : null,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= forecast.length) return const Text('');
                  final date = forecast[index].date;
                  return Text(
                    DateFormat('MM/dd').format(date),
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: range > 0 ? range / 5 : 1,
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildBarChart(List<ForecastEntry> forecast, String currencySymbol) {
    if (forecast.isEmpty) return const Center(child: Text('No data'));
    
    // Group by week for better visibility
    final weeklyData = <String, Map<String, double>>{};
    for (var entry in forecast) {
      final weekKey = DateFormat('MM/dd').format(
        entry.date.subtract(Duration(days: entry.date.weekday - 1))
      );
      if (!weeklyData.containsKey(weekKey)) {
        weeklyData[weekKey] = {'income': 0, 'expenses': 0};
      }
      weeklyData[weekKey]!['income'] = weeklyData[weekKey]!['income']! + entry.income;
      weeklyData[weekKey]!['expenses'] = weeklyData[weekKey]!['expenses']! + entry.expenses;
    }
    
    final maxValue = weeklyData.values.expand((v) => v.values).reduce((a, b) => a > b ? a : b);
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          maxY: maxValue * 1.1,
          barGroups: weeklyData.entries.map((entry) {
            final index = weeklyData.keys.toList().indexOf(entry.key);
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: entry.value['income']!,
                  color: Colors.green,
                  width: 16,
                ),
                BarChartRodData(
                  toY: entry.value['expenses']!,
                  color: Colors.red,
                  width: 16,
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '$currencySymbol${value.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final keys = weeklyData.keys.toList();
                  if (value.toInt() < keys.length) {
                    return Text(
                      keys[value.toInt()],
                      style: const TextStyle(fontSize: 10),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildStackedChart(List<ForecastEntry> forecast, String currencySymbol) {
    if (forecast.isEmpty) return const Center(child: Text('No data'));
    
    // Group by week
    final weeklyData = <String, Map<String, double>>{};
    for (var entry in forecast) {
      final weekKey = DateFormat('MM/dd').format(
        entry.date.subtract(Duration(days: entry.date.weekday - 1))
      );
      if (!weeklyData.containsKey(weekKey)) {
        weeklyData[weekKey] = {'income': 0, 'expenses': 0, 'net': 0};
      }
      weeklyData[weekKey]!['income'] = weeklyData[weekKey]!['income']! + entry.income;
      weeklyData[weekKey]!['expenses'] = weeklyData[weekKey]!['expenses']! + entry.expenses;
      weeklyData[weekKey]!['net'] = weeklyData[weekKey]!['income']! - weeklyData[weekKey]!['expenses']!;
    }
    
    final maxValue = weeklyData.values.map((v) => v['income']! + v['expenses']!).reduce((a, b) => a > b ? a : b);
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          maxY: maxValue * 1.1,
          barGroups: weeklyData.entries.map((entry) {
            final index = weeklyData.keys.toList().indexOf(entry.key);
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: entry.value['income']! + entry.value['expenses']!,
                  rodStackItems: [
                    BarChartRodStackItem(0, entry.value['income']!, Colors.green),
                    BarChartRodStackItem(entry.value['income']!, entry.value['income']! + entry.value['expenses']!, Colors.red),
                  ],
                  width: 24,
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '$currencySymbol${value.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final keys = weeklyData.keys.toList();
                  if (value.toInt() < keys.length) {
                    return Text(
                      keys[value.toInt()],
                      style: const TextStyle(fontSize: 10),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  Widget _buildListView(List<ForecastEntry> forecast, String currencySymbol) {
    final dataProvider = context.read<DataProvider>();
    final overdraftLimit = dataProvider.overdraftLimit;
    
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: forecast.length,
      itemBuilder: (context, index) {
        final entry = forecast[index];
        final isDepletion = entry.balance < -overdraftLimit;
        final isOverdraft = entry.balance < 0 && entry.balance >= -overdraftLimit;
        final dateFormat = DateFormat('EEE, MMM dd');
        
        return Card(
          color: isDepletion ? 
            Theme.of(context).colorScheme.errorContainer : 
            isOverdraft ?
            Colors.orange.shade50 :
            null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isDepletion ? 
                Theme.of(context).colorScheme.error : 
                isOverdraft ?
                Colors.orange :
                Theme.of(context).colorScheme.primary,
              child: Text(
                '${entry.date.day}',
                style: TextStyle(
                  color: isDepletion ? 
                    Theme.of(context).colorScheme.onError : 
                    isOverdraft ?
                    Colors.white :
                    Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            title: Text(dateFormat.format(entry.date)),
            subtitle: Row(
              children: [
                if (entry.income > 0) ...[
                  Icon(Icons.arrow_upward, size: 16, color: Colors.green),
                  Text(
                    '$currencySymbol${entry.income.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.green),
                  ),
                  const SizedBox(width: 8),
                ],
                if (entry.expenses > 0) ...[
                  Icon(Icons.arrow_downward, size: 16, color: Colors.red),
                  Text(
                    '$currencySymbol${entry.expenses.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$currencySymbol${entry.balance.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDepletion ? 
                      Theme.of(context).colorScheme.error : 
                      isOverdraft ?
                      Colors.orange.shade700 :
                      null,
                  ),
                ),
                if (isOverdraft && overdraftLimit > 0)
                  Text(
                    'Overdraft',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.orange.shade600,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}