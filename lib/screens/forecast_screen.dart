import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_provider.dart';
import '../models/forecast_entry.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

enum ChartType { line, bar, stacked }

class _ForecastScreenState extends State<ForecastScreen> {
  bool _showChart = true;
  ChartType _chartType = ChartType.line;
  int _selectedDays = 30;
  ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cash Flow Analysis'),
        actions: [
          if (_showChart)
            PopupMenuButton<ChartType>(
              icon: Icon(
                _chartType == ChartType.line ? Icons.show_chart :
                _chartType == ChartType.bar ? Icons.bar_chart :
                Icons.stacked_bar_chart
              ),
              onSelected: (ChartType type) {
                setState(() {
                  _chartType = type;
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: ChartType.line,
                  child: Row(
                    children: [
                      Icon(Icons.show_chart),
                      SizedBox(width: 8),
                      Text('Line Chart'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: ChartType.bar,
                  child: Row(
                    children: [
                      Icon(Icons.bar_chart),
                      SizedBox(width: 8),
                      Text('Bar Chart'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: ChartType.stacked,
                  child: Row(
                    children: [
                      Icon(Icons.stacked_bar_chart),
                      SizedBox(width: 8),
                      Text('Stacked Chart'),
                    ],
                  ),
                ),
              ],
            ),
          IconButton(
            icon: Icon(_showChart ? Icons.list : Icons.show_chart),
            onPressed: () {
              setState(() {
                _showChart = !_showChart;
              });
            },
            tooltip: _showChart ? 'Show List' : 'Show Chart',
          ),
        ],
      ),
      body: Consumer<DataProvider>(
        builder: (context, dataProvider, child) {
          final forecast = dataProvider.generateForecast();
          final currencySymbol = dataProvider.currencySymbol;
          final forecastDays = dataProvider.forecastDays;
          
          if (forecast.isEmpty) {
            return const Center(
              child: Text('No forecast data available'),
            );
          }

          // Apply selected time period filter
          final filteredForecast = forecast.take(_selectedDays).toList();
          
          // In landscape mode, show only the chart/list without header
          if (isLandscape) {
            return _showChart
                ? _buildChartViewWithType(filteredForecast, currencySymbol, _chartType)
                : _buildListView(filteredForecast, currencySymbol);
          }

          // In portrait mode, show controls and chart/list
          return Column(
            children: [
              // Time Period Selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text(
                        'Period: ',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('7 Days'),
                        selected: _selectedDays == 7,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedDays = 7);
                        },
                      ),
                      SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('30 Days'),
                        selected: _selectedDays == 30,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedDays = 30);
                        },
                      ),
                      SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('90 Days'),
                        selected: _selectedDays == 90,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedDays = 90);
                        },
                      ),
                      SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('365 Days'),
                        selected: _selectedDays == 365,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedDays = 365);
                        },
                      ),
                    ],
                  ),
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
      ),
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
    // Prepare chart data
    final spots = <FlSpot>[];
    double minY = double.infinity;
    double maxY = double.negativeInfinity;
    
    for (int i = 0; i < forecast.length; i++) {
      final balance = forecast[i].balance;
      spots.add(FlSpot(i.toDouble(), balance));
      if (balance < minY) minY = balance;
      if (balance > maxY) maxY = balance;
    }

    // Add padding to Y axis
    final yPadding = (maxY - minY) * 0.1;
    minY -= yPadding;
    maxY += yPadding;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: (maxY - minY) / 5,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                strokeWidth: 1,
              );
            },
            getDrawingVerticalLine: (value) {
              return FlLine(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: forecast.length > 30 ? forecast.length / 6 : 7,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < forecast.length) {
                    final date = forecast[value.toInt()].date;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        DateFormat('MM/dd').format(date),
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: (maxY - minY) / 5,
                reservedSize: 60,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '$currencySymbol${value.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
              width: 1,
            ),
          ),
          minX: 0,
          maxX: (forecast.length - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
              ),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              // Show negative area in red
              aboveBarData: BarAreaData(
                show: true,
                color: Colors.transparent,
                cutOffY: 0,
                applyCutOffY: true,
              ),
            ),
            // Zero line
            if (minY < 0 && maxY > 0)
              LineChartBarData(
                spots: [
                  FlSpot(0, 0),
                  FlSpot((forecast.length - 1).toDouble(), 0),
                ],
                isCurved: false,
                color: Colors.red.withOpacity(0.5),
                barWidth: 1,
                dotData: const FlDotData(show: false),
              ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              tooltipBgColor: Theme.of(context).colorScheme.surfaceVariant,
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  final flSpot = barSpot;
                  if (flSpot.x.toInt() >= 0 && flSpot.x.toInt() < forecast.length) {
                    final entry = forecast[flSpot.x.toInt()];
                    return LineTooltipItem(
                      '${DateFormat('MMM dd').format(entry.date)}\n$currencySymbol${entry.balance.toStringAsFixed(2)}',
                      TextStyle(
                        color: entry.balance >= 0 ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }
                  return null;
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart(List<ForecastEntry> forecast, String currencySymbol) {
    // Prepare data for bar chart
    final List<BarChartGroupData> barGroups = [];
    double maxY = 0;
    
    // Group data by week for better visualization
    final int groupSize = forecast.length > 30 ? 7 : 1;
    
    for (int i = 0; i < forecast.length; i += groupSize) {
      final endIndex = (i + groupSize < forecast.length) ? i + groupSize : forecast.length;
      final weekData = forecast.sublist(i, endIndex);
      
      final weekIncome = weekData.fold<double>(0, (sum, e) => sum + e.income);
      final weekExpenses = weekData.fold<double>(0, (sum, e) => sum + e.expenses);
      
      maxY = [maxY, weekIncome, weekExpenses].reduce((a, b) => a > b ? a : b);
      
      barGroups.add(
        BarChartGroupData(
          x: i ~/ groupSize,
          barRods: [
            BarChartRodData(
              toY: weekIncome,
              color: Colors.green,
              width: 12,
            ),
            BarChartRodData(
              toY: weekExpenses,
              color: Colors.red,
              width: 12,
            ),
          ],
        ),
      );
    }
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                color: Colors.green,
              ),
              SizedBox(width: 4),
              Text('Income'),
              SizedBox(width: 16),
              Container(
                width: 12,
                height: 12,
                color: Colors.red,
              ),
              SizedBox(width: 4),
              Text('Expenses'),
            ],
          ),
          SizedBox(height: 16),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY * 1.1,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: Colors.blueGrey,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final label = rodIndex == 0 ? 'Income' : 'Expenses';
                      return BarTooltipItem(
                        '$label\n$currencySymbol${rod.toY.toStringAsFixed(0)}',
                        TextStyle(color: Colors.white),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt() * groupSize;
                        if (index < forecast.length) {
                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              groupSize > 1 ? 'W${value.toInt() + 1}' :
                              DateFormat('d').format(forecast[index].date),
                              style: TextStyle(fontSize: 10),
                            ),
                          );
                        }
                        return Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '$currencySymbol${value.toInt()}',
                          style: TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStackedChart(List<ForecastEntry> forecast, String currencySymbol) {
    // Prepare data for stacked bar chart showing balance changes
    final List<BarChartGroupData> barGroups = [];
    double maxY = 0;
    double minY = 0;
    
    // Group data by week for better visualization
    final int groupSize = forecast.length > 30 ? 7 : 1;
    
    for (int i = 0; i < forecast.length; i += groupSize) {
      final endIndex = (i + groupSize < forecast.length) ? i + groupSize : forecast.length;
      final weekData = forecast.sublist(i, endIndex);
      
      final weekIncome = weekData.fold<double>(0, (sum, e) => sum + e.income);
      final weekExpenses = weekData.fold<double>(0, (sum, e) => sum + e.expenses);
      final netChange = weekIncome - weekExpenses;
      
      maxY = [maxY, weekIncome].reduce((a, b) => a > b ? a : b);
      minY = [minY, -weekExpenses].reduce((a, b) => a < b ? a : b);
      
      barGroups.add(
        BarChartGroupData(
          x: i ~/ groupSize,
          barRods: [
            BarChartRodData(
              toY: weekIncome,
              color: Colors.green.shade400,
              width: 20,
              rodStackItems: [
                BarChartRodStackItem(0, weekIncome, Colors.green.shade400),
              ],
            ),
            BarChartRodData(
              toY: -weekExpenses,
              color: Colors.red.shade400,
              width: 20,
            ),
          ],
        ),
      );
    }
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Title and Legend
          Text(
            'Income vs Expenses Flow',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.arrow_upward, color: Colors.green, size: 16),
              Text(' Income', style: TextStyle(fontSize: 12)),
              SizedBox(width: 16),
              Icon(Icons.arrow_downward, color: Colors.red, size: 16),
              Text(' Expenses', style: TextStyle(fontSize: 12)),
            ],
          ),
          SizedBox(height: 16),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY * 1.1,
                minY: minY * 1.1,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: Colors.blueGrey,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      if (rod.toY > 0) {
                        return BarTooltipItem(
                          'Income\n$currencySymbol${rod.toY.toStringAsFixed(0)}',
                          TextStyle(color: Colors.green),
                        );
                      } else {
                        return BarTooltipItem(
                          'Expenses\n$currencySymbol${rod.toY.abs().toStringAsFixed(0)}',
                          TextStyle(color: Colors.red),
                        );
                      }
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt() * groupSize;
                        if (index < forecast.length) {
                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              groupSize > 1 ? 'Week ${value.toInt() + 1}' :
                              DateFormat('MMM d').format(forecast[index].date),
                              style: TextStyle(fontSize: 10),
                            ),
                          );
                        }
                        return Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '$currencySymbol${value.abs().toInt()}',
                          style: TextStyle(fontSize: 10),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: (maxY - minY) / 5,
                  drawHorizontalLine: true,
                  getDrawingHorizontalLine: (value) {
                    if (value == 0) {
                      return FlLine(
                        color: Theme.of(context).colorScheme.outline,
                        strokeWidth: 2,
                      );
                    }
                    return FlLine(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<ForecastEntry> forecast, String currencySymbol) {
    final dateFormat = DateFormat('EEE, MMM dd');
    
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: forecast.length,
      itemBuilder: (context, index) {
        final entry = forecast[index];
        final isToday = DateUtils.isSameDay(entry.date, DateTime.now());
        
        return Card(
          color: isToday 
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: entry.balance >= 0 
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              child: Icon(
                entry.balance >= 0 ? Icons.trending_up : Icons.trending_down,
                color: entry.balance >= 0 ? Colors.green : Colors.red,
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateFormat.format(entry.date),
                  style: TextStyle(
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                Text(
                  '$currencySymbol${entry.balance.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: entry.balance >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            subtitle: entry.hasTransactions
                ? Row(
                    children: [
                      if (entry.income > 0)
                        Chip(
                          label: Text(
                            '+$currencySymbol${entry.income.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: Colors.green.withOpacity(0.2),
                          visualDensity: VisualDensity.compact,
                        ),
                      if (entry.income > 0 && entry.expenses > 0)
                        const SizedBox(width: 8),
                      if (entry.expenses > 0)
                        Chip(
                          label: Text(
                            '-$currencySymbol${entry.expenses.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: Colors.red.withOpacity(0.2),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  )
                : null,
            children: [
              if (entry.incomeDetails.isNotEmpty) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Income',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                      ...entry.incomeDetails.map((detail) => Padding(
                        padding: const EdgeInsets.only(left: 16, top: 4),
                        child: Text(detail),
                      )),
                    ],
                  ),
                ),
              ],
              if (entry.expenseDetails.isNotEmpty) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expenses',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                      ...entry.expenseDetails.map((detail) => Padding(
                        padding: const EdgeInsets.only(left: 16, top: 4),
                        child: Text(detail),
                      )),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

}