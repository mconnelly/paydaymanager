import 'package:flutter/material.dart';
import '../models/employer.dart';
import '../models/expense.dart';
import '../models/forecast_entry.dart';
import '../models/payment_schedule.dart';
import '../models/adhoc_transaction.dart';
import '../services/database_service.dart';

class DataProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  List<Employer> _employers = [];
  List<Expense> _expenses = [];
  List<AdhocTransaction> _adhocTransactions = [];
  double _openingBalance = 0.0;
  String _currencySymbol = '\$';
  int _forecastDays = 30;
  double _overdraftLimit = 0.0;
  double _overdraftAnnualInterestRate = 0.0;
  
  List<Employer> get employers => _employers;
  List<Expense> get expenses => _expenses;
  List<AdhocTransaction> get adhocTransactions => _adhocTransactions;
  List<Employer> get activeEmployers => _employers.where((e) => e.isActive).toList();
  List<Expense> get activeExpenses => _expenses.where((e) => e.isActive).toList();
  double get openingBalance => _openingBalance;
  String get currencySymbol => _currencySymbol;
  int get forecastDays => _forecastDays;
  double get overdraftLimit => _overdraftLimit;
  double get overdraftAnnualInterestRate => _overdraftAnnualInterestRate;
  double get overdraftDailyInterestRate => _overdraftAnnualInterestRate / 365;

  Future<void> loadData() async {
    _employers = await _db.getEmployers();
    _expenses = await _db.getExpenses();
    _adhocTransactions = await _db.getAdhocTransactions();
    _openingBalance = await _db.getOpeningBalance();
    _currencySymbol = await _db.getCurrencySymbol();
    _forecastDays = await _db.getForecastDays();
    _overdraftLimit = await _db.getOverdraftLimit();
    _overdraftAnnualInterestRate = await _db.getOverdraftAnnualInterestRate();
    notifyListeners();
  }

  // Employer operations
  Future<void> addEmployer(Employer employer) async {
    await _db.insertEmployer(employer);
    _employers.add(employer);
    notifyListeners();
  }

  Future<void> updateEmployer(Employer employer) async {
    await _db.updateEmployer(employer);
    int index = _employers.indexWhere((e) => e.id == employer.id);
    if (index != -1) {
      _employers[index] = employer;
      notifyListeners();
    }
  }

  Future<void> deleteEmployer(String id) async {
    await _db.deleteEmployer(id);
    _employers.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> toggleEmployerActive(String id) async {
    int index = _employers.indexWhere((e) => e.id == id);
    if (index != -1) {
      final employer = _employers[index].copyWith(isActive: !_employers[index].isActive);
      await updateEmployer(employer);
    }
  }

  // Expense operations
  Future<void> addExpense(Expense expense) async {
    await _db.insertExpense(expense);
    _expenses.add(expense);
    notifyListeners();
  }

  Future<void> updateExpense(Expense expense) async {
    await _db.updateExpense(expense);
    int index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
      notifyListeners();
    }
  }

  Future<void> deleteExpense(String id) async {
    await _db.deleteExpense(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> toggleExpenseActive(String id) async {
    int index = _expenses.indexWhere((e) => e.id == id);
    if (index != -1) {
      final expense = _expenses[index].copyWith(isActive: !_expenses[index].isActive);
      await updateExpense(expense);
    }
  }

  // Ad-hoc transaction operations
  Future<void> addAdhocTransaction(AdhocTransaction transaction) async {
    await _db.insertAdhocTransaction(transaction);
    _adhocTransactions.add(transaction);
    notifyListeners();
  }

  Future<void> updateAdhocTransaction(AdhocTransaction transaction) async {
    await _db.updateAdhocTransaction(transaction);
    int index = _adhocTransactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _adhocTransactions[index] = transaction;
      notifyListeners();
    }
  }

  Future<void> deleteAdhocTransaction(String id) async {
    await _db.deleteAdhocTransaction(id);
    _adhocTransactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // Settings operations
  Future<void> setOpeningBalance(double balance) async {
    await _db.setOpeningBalance(balance);
    _openingBalance = balance;
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    await _db.setCurrencySymbol(symbol);
    _currencySymbol = symbol;
    notifyListeners();
  }

  Future<void> setForecastDays(int days) async {
    await _db.setForecastDays(days);
    _forecastDays = days;
    notifyListeners();
  }

  Future<void> setOverdraftLimit(double limit) async {
    await _db.setOverdraftLimit(limit);
    _overdraftLimit = limit;
    notifyListeners();
  }

  Future<void> setOverdraftAnnualInterestRate(double rate) async {
    await _db.setOverdraftAnnualInterestRate(rate);
    _overdraftAnnualInterestRate = rate;
    notifyListeners();
  }

  // Forecast generation
  List<ForecastEntry> generateForecast({int? customDays}) {
    final days = customDays ?? _forecastDays;
    List<ForecastEntry> forecast = [];
    double runningBalance = _openingBalance;
    DateTime currentDate = DateTime.now();
    
    for (int i = 0; i <= days; i++) {
      DateTime forecastDate = currentDate.add(Duration(days: i));
      double dayIncome = 0;
      double dayExpenses = 0;
      List<String> incomeDetails = [];
      List<String> expenseDetails = [];
      
      // Calculate income for this day
      for (Employer employer in activeEmployers) {
        if (_shouldPayOnDate(employer, forecastDate)) {
          dayIncome += employer.amount;
          incomeDetails.add('${employer.name}: $_currencySymbol${employer.amount.toStringAsFixed(2)}');
        }
      }
      
      // Calculate expenses for this day
      for (Expense expense in activeExpenses) {
        if (_shouldExpenseOccurOnDate(expense, forecastDate)) {
          dayExpenses += expense.amount;
          expenseDetails.add('${expense.name}: $_currencySymbol${expense.amount.toStringAsFixed(2)}');
        }
      }
      
      // Add ad-hoc transactions for this day
      for (AdhocTransaction transaction in _adhocTransactions) {
        if (_isSameDay(transaction.date, forecastDate)) {
          if (transaction.type == TransactionType.income) {
            dayIncome += transaction.amount;
            incomeDetails.add('${transaction.name}: $_currencySymbol${transaction.amount.toStringAsFixed(2)}');
          } else {
            dayExpenses += transaction.amount;
            expenseDetails.add('${transaction.name}: $_currencySymbol${transaction.amount.toStringAsFixed(2)}');
          }
        }
      }
      
      runningBalance = runningBalance + dayIncome - dayExpenses;
      
      forecast.add(ForecastEntry(
        date: forecastDate,
        income: dayIncome,
        expenses: dayExpenses,
        balance: runningBalance,
        incomeDetails: incomeDetails,
        expenseDetails: expenseDetails,
      ));
    }
    
    return forecast;
  }

  bool _shouldPayOnDate(Employer employer, DateTime date) {
    switch (employer.schedule) {
      case PaymentSchedule.daily:
        return true;
      
      case PaymentSchedule.weekly:
        return employer.dayOfWeek != null && date.weekday == employer.dayOfWeek;
      
      case PaymentSchedule.biweekly:
        if (employer.biweeklyStartDate == null) return false;
        final daysDiff = date.difference(employer.biweeklyStartDate!).inDays;
        return daysDiff >= 0 && daysDiff % 14 == 0;
      
      case PaymentSchedule.monthly:
        if (employer.dayOfMonth == null) return false;
        // Handle end-of-month dates
        final lastDayOfMonth = DateTime(date.year, date.month + 1, 0).day;
        final targetDay = employer.dayOfMonth! > lastDayOfMonth 
            ? lastDayOfMonth 
            : employer.dayOfMonth!;
        return date.day == targetDay;
    }
  }

  bool _shouldExpenseOccurOnDate(Expense expense, DateTime date) {
    // Currently expenses are only monthly
    if (expense.schedule != PaymentSchedule.monthly || expense.dayOfMonth == null) {
      return false;
    }
    
    // Handle end-of-month dates
    final lastDayOfMonth = DateTime(date.year, date.month + 1, 0).day;
    final targetDay = expense.dayOfMonth! > lastDayOfMonth 
        ? lastDayOfMonth 
        : expense.dayOfMonth!;
    return date.day == targetDay;
  }

  // Get next payment date for an employer
  DateTime? getNextPaymentDate(Employer employer) {
    DateTime today = DateTime.now();
    
    for (int i = 0; i <= 365; i++) {
      DateTime checkDate = today.add(Duration(days: i));
      if (_shouldPayOnDate(employer, checkDate)) {
        return checkDate;
      }
    }
    
    return null;
  }

  // Get next expense date
  DateTime? getNextExpenseDate(Expense expense) {
    DateTime today = DateTime.now();
    
    for (int i = 0; i <= 365; i++) {
      DateTime checkDate = today.add(Duration(days: i));
      if (_shouldExpenseOccurOnDate(expense, checkDate)) {
        return checkDate;
      }
    }
    
    return null;
  }

  // Check for balance warnings
  bool hasDepletionWarning() {
    final forecast = generateForecast();
    // Warn when balance goes below negative overdraft limit
    final depletionThreshold = -_overdraftLimit;
    return forecast.any((entry) => entry.balance < depletionThreshold);
  }

  DateTime? getFirstDepletionDate() {
    final forecast = generateForecast();
    final depletionThreshold = -_overdraftLimit;
    final negativeEntry = forecast.firstWhere(
      (entry) => entry.balance < depletionThreshold,
      orElse: () => ForecastEntry(
        date: DateTime.now(),
        income: 0,
        expenses: 0,
        balance: 0,
      ),
    );
    
    return negativeEntry.balance < depletionThreshold ? negativeEntry.date : null;
  }

  // Check for overdraft usage warning (when balance is negative but within overdraft limit)
  bool hasOverdraftWarning() {
    final forecast = generateForecast();
    return forecast.any((entry) => entry.balance < 0 && entry.balance >= -_overdraftLimit);
  }

  DateTime? getFirstOverdraftDate() {
    final forecast = generateForecast();
    final overdraftEntry = forecast.firstWhere(
      (entry) => entry.balance < 0 && entry.balance >= -_overdraftLimit,
      orElse: () => ForecastEntry(
        date: DateTime.now(),
        income: 0,
        expenses: 0,
        balance: 0,
      ),
    );
    
    return (overdraftEntry.balance < 0 && overdraftEntry.balance >= -_overdraftLimit) 
        ? overdraftEntry.date 
        : null;
  }

  // Calculate accumulated interest for a given forecast period
  double calculateAccumulatedInterest({int? customDays}) {
    if (_overdraftAnnualInterestRate == 0) return 0.0;
    
    final forecast = generateForecast(customDays: customDays);
    double totalInterest = 0.0;
    double dailyRate = _overdraftAnnualInterestRate / 365 / 100; // Convert annual % to daily decimal
    
    for (var entry in forecast) {
      if (entry.balance < 0) {
        // Calculate daily interest on the negative balance
        double overdraftAmount = entry.balance.abs();
        double dailyInterest = overdraftAmount * dailyRate;
        totalInterest += dailyInterest;
      }
    }
    
    return totalInterest;
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}