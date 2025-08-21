import 'package:uuid/uuid.dart';
import 'payment_schedule.dart';

class Expense {
  final String id;
  final String name;
  final double amount;
  final PaymentSchedule schedule;
  final int? dayOfMonth; // For monthly (1-31)
  final bool isActive;
  final DateTime createdAt;

  Expense({
    String? id,
    required this.name,
    required this.amount,
    required this.schedule,
    this.dayOfMonth,
    this.isActive = true,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'schedule': schedule.toJson(),
      'day_of_month': dayOfMonth,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      name: json['name'],
      amount: (json['amount'] as num).toDouble(),
      schedule: PaymentSchedule.fromJson(json['schedule']),
      dayOfMonth: json['day_of_month'],
      isActive: json['is_active'] == 1,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Expense copyWith({
    String? id,
    String? name,
    double? amount,
    PaymentSchedule? schedule,
    int? dayOfMonth,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      schedule: schedule ?? this.schedule,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}