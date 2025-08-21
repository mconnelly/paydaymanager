import 'dart:math';
import '../models/employer.dart';
import '../models/expense.dart';
import '../models/adhoc_transaction.dart';
import '../models/payment_schedule.dart';

class TestDataGenerator {
  static final Random _random = Random();

  // Scenario 1: Many incomes, 1 expense
  static TestScenario generateManyIncomesOneExpense() {
    final employers = <Employer>[];
    final expenses = <Expense>[];
    final adhocTransactions = <AdhocTransaction>[];

    // Generate 5-8 income sources with varying schedules
    final incomeCount = 5 + _random.nextInt(4);
    for (int i = 0; i < incomeCount; i++) {
      final schedules = [
        PaymentSchedule.weekly,
        PaymentSchedule.biweekly,
        PaymentSchedule.monthly
      ];
      final schedule = schedules[_random.nextInt(schedules.length)];
      
      employers.add(Employer(
        id: 'emp_${i + 1}',
        name: 'Income Source ${i + 1}',
        amount: 500 + _random.nextInt(2000).toDouble(),
        schedule: schedule,
        dayOfWeek: schedule == PaymentSchedule.weekly ? _random.nextInt(7) + 1 : null,
        dayOfMonth: schedule == PaymentSchedule.monthly ? _random.nextInt(28) + 1 : null,
        biweeklyStartDate: schedule == PaymentSchedule.biweekly 
            ? DateTime.now().subtract(Duration(days: _random.nextInt(14))) 
            : null,
        isActive: true,
        createdAt: DateTime.now(),
      ));
    }

    // Add one major expense
    expenses.add(Expense(
      id: 'exp_1',
      name: 'Monthly Rent',
      amount: 1500 + _random.nextInt(1000).toDouble(),
      schedule: PaymentSchedule.monthly,
      dayOfMonth: 1,
      isActive: true,
      createdAt: DateTime.now(),
    ));

    return TestScenario(
      name: 'Many Incomes, One Expense',
      description: 'Multiple income streams with a single major expense',
      employers: employers,
      expenses: expenses,
      adhocTransactions: adhocTransactions,
      openingBalance: 2000.0,
      overdraftLimit: 500.0,
      overdraftAnnualInterest: 18.25,
    );
  }

  // Scenario 2: Many expenses, 1 income
  static TestScenario generateManyExpensesOneIncome() {
    final employers = <Employer>[];
    final expenses = <Expense>[];
    final adhocTransactions = <AdhocTransaction>[];

    // Add one main income source
    employers.add(Employer(
      id: 'emp_1',
      name: 'Monthly Salary',
      amount: 4000 + _random.nextInt(2000).toDouble(),
      schedule: PaymentSchedule.monthly,
      dayOfMonth: 25,
      isActive: true,
      createdAt: DateTime.now(),
    ));

    // Generate 8-12 expenses with varying amounts
    final expenseCount = 8 + _random.nextInt(5);
    final expenseNames = [
      'Rent', 'Utilities', 'Internet', 'Phone', 'Insurance',
      'Groceries', 'Transport', 'Gym', 'Streaming Services',
      'Credit Card', 'Loan Payment', 'Medical'
    ];
    
    for (int i = 0; i < expenseCount && i < expenseNames.length; i++) {
      expenses.add(Expense(
        id: 'exp_${i + 1}',
        name: expenseNames[i],
        amount: 50 + _random.nextInt(800).toDouble(),
        schedule: PaymentSchedule.monthly,
        dayOfMonth: _random.nextInt(28) + 1,
        isActive: true,
        createdAt: DateTime.now(),
      ));
    }

    return TestScenario(
      name: 'Many Expenses, One Income',
      description: 'Single income source with multiple regular expenses',
      employers: employers,
      expenses: expenses,
      adhocTransactions: adhocTransactions,
      openingBalance: 1500.0,
      overdraftLimit: 1000.0,
      overdraftAnnualInterest: 29.2,
    );
  }

  // Scenario 3: Many income and expense streams
  static TestScenario generateBalancedStreams() {
    final employers = <Employer>[];
    final expenses = <Expense>[];
    final adhocTransactions = <AdhocTransaction>[];

    // Generate 3-5 income sources
    final incomeCount = 3 + _random.nextInt(3);
    final incomeNames = [
      'Main Job', 'Freelance Work', 'Part-time Job', 'Investment Returns', 'Rental Income'
    ];
    
    for (int i = 0; i < incomeCount && i < incomeNames.length; i++) {
      final schedules = [
        PaymentSchedule.weekly,
        PaymentSchedule.biweekly,
        PaymentSchedule.monthly
      ];
      final schedule = schedules[_random.nextInt(schedules.length)];
      
      employers.add(Employer(
        id: 'emp_${i + 1}',
        name: incomeNames[i],
        amount: 800 + _random.nextInt(2500).toDouble(),
        schedule: schedule,
        dayOfWeek: schedule == PaymentSchedule.weekly ? _random.nextInt(7) + 1 : null,
        dayOfMonth: schedule == PaymentSchedule.monthly ? _random.nextInt(28) + 1 : null,
        biweeklyStartDate: schedule == PaymentSchedule.biweekly 
            ? DateTime.now().subtract(Duration(days: _random.nextInt(14))) 
            : null,
        isActive: true,
        createdAt: DateTime.now(),
      ));
    }

    // Generate 5-7 expenses
    final expenseCount = 5 + _random.nextInt(3);
    final expenseNames = [
      'Mortgage', 'Car Payment', 'Insurance', 'Utilities',
      'Internet & Phone', 'Groceries', 'Entertainment'
    ];
    
    for (int i = 0; i < expenseCount && i < expenseNames.length; i++) {
      expenses.add(Expense(
        id: 'exp_${i + 1}',
        name: expenseNames[i],
        amount: 100 + _random.nextInt(1200).toDouble(),
        schedule: PaymentSchedule.monthly,
        dayOfMonth: _random.nextInt(28) + 1,
        isActive: true,
        createdAt: DateTime.now(),
      ));
    }

    return TestScenario(
      name: 'Balanced Streams',
      description: 'Multiple income and expense streams in balance',
      employers: employers,
      expenses: expenses,
      adhocTransactions: adhocTransactions,
      openingBalance: 3000.0,
      overdraftLimit: 2000.0,
      overdraftAnnualInterest: 21.9,
    );
  }

  // Scenario 4: 1 expense with frequent adhoc transactions
  static TestScenario generateAdhocHeavy() {
    final employers = <Employer>[];
    final expenses = <Expense>[];
    final adhocTransactions = <AdhocTransaction>[];

    // Add one regular expense
    expenses.add(Expense(
      id: 'exp_1',
      name: 'Monthly Subscription',
      amount: 50.0,
      schedule: PaymentSchedule.monthly,
      dayOfMonth: 15,
      isActive: true,
      createdAt: DateTime.now(),
    ));

    // Generate 15-25 adhoc transactions over the next 60 days
    final adhocCount = 15 + _random.nextInt(11);
    final incomeNames = ['Bonus', 'Gift', 'Refund', 'Side Gig', 'Sale'];
    final expenseNames = ['Shopping', 'Dining', 'Entertainment', 'Repair', 'Emergency'];
    
    for (int i = 0; i < adhocCount; i++) {
      final isIncome = _random.nextBool();
      final names = isIncome ? incomeNames : expenseNames;
      
      adhocTransactions.add(AdhocTransaction(
        id: 'adhoc_${i + 1}',
        name: names[_random.nextInt(names.length)],
        description: 'Transaction ${i + 1}',
        amount: 20 + _random.nextInt(500).toDouble(),
        date: DateTime.now().add(Duration(days: _random.nextInt(60))),
        type: isIncome ? TransactionType.income : TransactionType.expense,
        createdAt: DateTime.now(),
      ));
    }

    return TestScenario(
      name: 'Adhoc Heavy',
      description: 'Minimal regular transactions with frequent one-time payments',
      employers: employers,
      expenses: expenses,
      adhocTransactions: adhocTransactions,
      openingBalance: 1000.0,
      overdraftLimit: 300.0,
      overdraftAnnualInterest: 36.5,
    );
  }

  // Clear all test data
  static TestScenario generateClearData() {
    return TestScenario(
      name: 'Clear Data',
      description: 'Removes all test data',
      employers: [],
      expenses: [],
      adhocTransactions: [],
      openingBalance: 0.0,
      overdraftLimit: 0.0,
      overdraftAnnualInterest: 0.0,
    );
  }
}

class TestScenario {
  final String name;
  final String description;
  final List<Employer> employers;
  final List<Expense> expenses;
  final List<AdhocTransaction> adhocTransactions;
  final double openingBalance;
  final double overdraftLimit;
  final double overdraftAnnualInterest;

  TestScenario({
    required this.name,
    required this.description,
    required this.employers,
    required this.expenses,
    required this.adhocTransactions,
    required this.openingBalance,
    required this.overdraftLimit,
    required this.overdraftAnnualInterest,
  });
}