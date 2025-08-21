enum PaymentSchedule {
  daily,
  weekly,
  biweekly,
  monthly;

  String get displayName {
    switch (this) {
      case PaymentSchedule.daily:
        return 'Daily';
      case PaymentSchedule.weekly:
        return 'Weekly';
      case PaymentSchedule.biweekly:
        return 'Biweekly';
      case PaymentSchedule.monthly:
        return 'Monthly';
    }
  }

  String toJson() => name;

  static PaymentSchedule fromJson(String json) {
    return PaymentSchedule.values.firstWhere(
      (e) => e.name == json,
      orElse: () => PaymentSchedule.monthly,
    );
  }
}