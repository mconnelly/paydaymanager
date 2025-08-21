import 'package:uuid/uuid.dart';
import 'payment_schedule.dart';

class Employer {
  final String id;
  final String name;
  final double amount;
  final PaymentSchedule schedule;
  final int? dayOfWeek; // For weekly (0-6, where 0 is Sunday)
  final int? dayOfMonth; // For monthly (1-31)
  final DateTime? biweeklyStartDate; // For biweekly calculation
  final bool isActive;
  final DateTime createdAt;

  Employer({
    String? id,
    required this.name,
    required this.amount,
    required this.schedule,
    this.dayOfWeek,
    this.dayOfMonth,
    this.biweeklyStartDate,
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
      'day_of_week': dayOfWeek,
      'day_of_month': dayOfMonth,
      'biweekly_start_date': biweeklyStartDate?.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Employer.fromJson(Map<String, dynamic> json) {
    return Employer(
      id: json['id'],
      name: json['name'],
      amount: (json['amount'] as num).toDouble(),
      schedule: PaymentSchedule.fromJson(json['schedule']),
      dayOfWeek: json['day_of_week'],
      dayOfMonth: json['day_of_month'],
      biweeklyStartDate: json['biweekly_start_date'] != null
          ? DateTime.parse(json['biweekly_start_date'])
          : null,
      isActive: json['is_active'] == 1,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Employer copyWith({
    String? id,
    String? name,
    double? amount,
    PaymentSchedule? schedule,
    int? dayOfWeek,
    int? dayOfMonth,
    DateTime? biweeklyStartDate,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Employer(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      schedule: schedule ?? this.schedule,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      biweeklyStartDate: biweeklyStartDate ?? this.biweeklyStartDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}