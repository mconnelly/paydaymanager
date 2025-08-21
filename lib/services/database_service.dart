import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/employer.dart';
import '../models/expense.dart';
import '../models/adhoc_transaction.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;
  SharedPreferences? _prefs;

  Future<void> _initStorage() async {
    if (kIsWeb) {
      _prefs = await SharedPreferences.getInstance();
    } else {
      if (_database == null) {
        _database = await _initDatabase();
      }
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'payday_manager.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE employers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        schedule TEXT NOT NULL,
        day_of_week INTEGER,
        day_of_month INTEGER,
        biweekly_start_date TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        schedule TEXT NOT NULL,
        day_of_month INTEGER,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE adhoc_transactions (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        type TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Set default settings
    await db.insert('settings', {'key': 'opening_balance', 'value': '0.0'});
    await db.insert('settings', {'key': 'currency_symbol', 'value': '\$'});
    await db.insert('settings', {'key': 'forecast_days', 'value': '30'});
  }

  // Employer CRUD operations
  Future<List<Employer>> getEmployers() async {
    await _initStorage();
    
    if (kIsWeb) {
      final String? employersJson = _prefs!.getString('employers');
      if (employersJson == null) return [];
      final List<dynamic> decoded = json.decode(employersJson);
      return decoded.map((e) => Employer.fromJson(e)).toList();
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('employers');
      return List.generate(maps.length, (i) => Employer.fromJson(maps[i]));
    }
  }

  Future<void> insertEmployer(Employer employer) async {
    await _initStorage();
    
    if (kIsWeb) {
      final employers = await getEmployers();
      employers.add(employer);
      final String encodedEmployers = json.encode(employers.map((e) => e.toJson()).toList());
      await _prefs!.setString('employers', encodedEmployers);
    } else {
      final db = await database;
      await db.insert(
        'employers',
        employer.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> updateEmployer(Employer employer) async {
    await _initStorage();
    
    if (kIsWeb) {
      final employers = await getEmployers();
      final index = employers.indexWhere((e) => e.id == employer.id);
      if (index != -1) {
        employers[index] = employer;
        final String encodedEmployers = json.encode(employers.map((e) => e.toJson()).toList());
        await _prefs!.setString('employers', encodedEmployers);
      }
    } else {
      final db = await database;
      await db.update(
        'employers',
        employer.toJson(),
        where: 'id = ?',
        whereArgs: [employer.id],
      );
    }
  }

  Future<void> deleteEmployer(String id) async {
    await _initStorage();
    
    if (kIsWeb) {
      final employers = await getEmployers();
      employers.removeWhere((e) => e.id == id);
      final String encodedEmployers = json.encode(employers.map((e) => e.toJson()).toList());
      await _prefs!.setString('employers', encodedEmployers);
    } else {
      final db = await database;
      await db.delete(
        'employers',
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  // Expense CRUD operations
  Future<List<Expense>> getExpenses() async {
    await _initStorage();
    
    if (kIsWeb) {
      final String? expensesJson = _prefs!.getString('expenses');
      if (expensesJson == null) return [];
      final List<dynamic> decoded = json.decode(expensesJson);
      return decoded.map((e) => Expense.fromJson(e)).toList();
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('expenses');
      return List.generate(maps.length, (i) => Expense.fromJson(maps[i]));
    }
  }

  Future<void> insertExpense(Expense expense) async {
    await _initStorage();
    
    if (kIsWeb) {
      final expenses = await getExpenses();
      expenses.add(expense);
      final String encodedExpenses = json.encode(expenses.map((e) => e.toJson()).toList());
      await _prefs!.setString('expenses', encodedExpenses);
    } else {
      final db = await database;
      await db.insert(
        'expenses',
        expense.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> updateExpense(Expense expense) async {
    await _initStorage();
    
    if (kIsWeb) {
      final expenses = await getExpenses();
      final index = expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        expenses[index] = expense;
        final String encodedExpenses = json.encode(expenses.map((e) => e.toJson()).toList());
        await _prefs!.setString('expenses', encodedExpenses);
      }
    } else {
      final db = await database;
      await db.update(
        'expenses',
        expense.toJson(),
        where: 'id = ?',
        whereArgs: [expense.id],
      );
    }
  }

  Future<void> deleteExpense(String id) async {
    await _initStorage();
    
    if (kIsWeb) {
      final expenses = await getExpenses();
      expenses.removeWhere((e) => e.id == id);
      final String encodedExpenses = json.encode(expenses.map((e) => e.toJson()).toList());
      await _prefs!.setString('expenses', encodedExpenses);
    } else {
      final db = await database;
      await db.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  // Settings operations
  Future<String> getSetting(String key, String defaultValue) async {
    await _initStorage();
    
    if (kIsWeb) {
      final value = _prefs!.getString('setting_$key');
      if (value == null) {
        await setSetting(key, defaultValue);
        return defaultValue;
      }
      return value;
    } else {
      final db = await database;
      final List<Map<String, dynamic>> result = await db.query(
        'settings',
        where: 'key = ?',
        whereArgs: [key],
      );
      
      if (result.isEmpty) {
        await setSetting(key, defaultValue);
        return defaultValue;
      }
      
      return result.first['value'] as String;
    }
  }

  Future<void> setSetting(String key, String value) async {
    await _initStorage();
    
    if (kIsWeb) {
      await _prefs!.setString('setting_$key', value);
    } else {
      final db = await database;
      await db.insert(
        'settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<double> getOpeningBalance() async {
    String value = await getSetting('opening_balance', '0.0');
    return double.tryParse(value) ?? 0.0;
  }

  Future<void> setOpeningBalance(double balance) async {
    await setSetting('opening_balance', balance.toString());
  }

  Future<String> getCurrencySymbol() async {
    return await getSetting('currency_symbol', '\$');
  }

  Future<void> setCurrencySymbol(String symbol) async {
    await setSetting('currency_symbol', symbol);
  }

  Future<int> getForecastDays() async {
    String value = await getSetting('forecast_days', '30');
    return int.tryParse(value) ?? 30;
  }

  Future<void> setForecastDays(int days) async {
    await setSetting('forecast_days', days.toString());
  }

  Future<double> getOverdraftLimit() async {
    String value = await getSetting('overdraft_limit', '0.0');
    return double.tryParse(value) ?? 0.0;
  }

  Future<void> setOverdraftLimit(double limit) async {
    await setSetting('overdraft_limit', limit.toString());
  }

  Future<double> getOverdraftAnnualInterestRate() async {
    String value = await getSetting('overdraft_annual_interest_rate', '0.0');
    return double.tryParse(value) ?? 0.0;
  }

  Future<void> setOverdraftAnnualInterestRate(double rate) async {
    await setSetting('overdraft_annual_interest_rate', rate.toString());
  }

  // Ad-hoc transaction operations
  Future<List<AdhocTransaction>> getAdhocTransactions() async {
    await _initStorage();
    
    if (kIsWeb) {
      final String? transactionsJson = _prefs!.getString('adhoc_transactions');
      if (transactionsJson == null) return [];
      final List<dynamic> decoded = json.decode(transactionsJson);
      return decoded.map((e) => AdhocTransaction.fromJson(e)).toList();
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('adhoc_transactions');
      return List.generate(maps.length, (i) => AdhocTransaction.fromJson(maps[i]));
    }
  }

  Future<void> insertAdhocTransaction(AdhocTransaction transaction) async {
    await _initStorage();
    
    if (kIsWeb) {
      final transactions = await getAdhocTransactions();
      transactions.add(transaction);
      final String encodedTransactions = json.encode(transactions.map((e) => e.toJson()).toList());
      await _prefs!.setString('adhoc_transactions', encodedTransactions);
    } else {
      final db = await database;
      await db.insert(
        'adhoc_transactions',
        transaction.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> updateAdhocTransaction(AdhocTransaction transaction) async {
    await _initStorage();
    
    if (kIsWeb) {
      final transactions = await getAdhocTransactions();
      final index = transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        transactions[index] = transaction;
        final String encodedTransactions = json.encode(transactions.map((e) => e.toJson()).toList());
        await _prefs!.setString('adhoc_transactions', encodedTransactions);
      }
    } else {
      final db = await database;
      await db.update(
        'adhoc_transactions',
        transaction.toJson(),
        where: 'id = ?',
        whereArgs: [transaction.id],
      );
    }
  }

  Future<void> deleteAdhocTransaction(String id) async {
    await _initStorage();
    
    if (kIsWeb) {
      final transactions = await getAdhocTransactions();
      transactions.removeWhere((t) => t.id == id);
      final String encodedTransactions = json.encode(transactions.map((e) => e.toJson()).toList());
      await _prefs!.setString('adhoc_transactions', encodedTransactions);
    } else {
      final db = await database;
      await db.delete(
        'adhoc_transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }
}