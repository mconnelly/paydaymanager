class ForecastEntry {
  final DateTime date;
  final double income;
  final double expenses;
  final double balance;
  final List<String> incomeDetails;
  final List<String> expenseDetails;

  ForecastEntry({
    required this.date,
    required this.income,
    required this.expenses,
    required this.balance,
    List<String>? incomeDetails,
    List<String>? expenseDetails,
  })  : incomeDetails = incomeDetails ?? [],
        expenseDetails = expenseDetails ?? [];

  double get netChange => income - expenses;

  bool get isNegative => balance < 0;

  bool get hasTransactions => income > 0 || expenses > 0;

  ForecastEntry copyWith({
    DateTime? date,
    double? income,
    double? expenses,
    double? balance,
    List<String>? incomeDetails,
    List<String>? expenseDetails,
  }) {
    return ForecastEntry(
      date: date ?? this.date,
      income: income ?? this.income,
      expenses: expenses ?? this.expenses,
      balance: balance ?? this.balance,
      incomeDetails: incomeDetails ?? this.incomeDetails,
      expenseDetails: expenseDetails ?? this.expenseDetails,
    );
  }
}