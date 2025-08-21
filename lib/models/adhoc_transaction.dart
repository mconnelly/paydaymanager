import 'package:uuid/uuid.dart';

enum TransactionType {
  income,
  expense;

  String get displayName {
    switch (this) {
      case TransactionType.income:
        return 'Income';
      case TransactionType.expense:
        return 'Expense';
    }
  }

  String toJson() => name;

  static TransactionType fromJson(String json) {
    return TransactionType.values.firstWhere(
      (e) => e.name == json,
      orElse: () => TransactionType.income,
    );
  }
}

class AdhocTransaction {
  final String id;
  final String name;
  final String description;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final DateTime createdAt;

  AdhocTransaction({
    String? id,
    required this.name,
    required this.description,
    required this.amount,
    required this.date,
    required this.type,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
      'type': type.toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AdhocTransaction.fromJson(Map<String, dynamic> json) {
    return AdhocTransaction(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date']),
      type: TransactionType.fromJson(json['type']),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  AdhocTransaction copyWith({
    String? id,
    String? name,
    String? description,
    double? amount,
    DateTime? date,
    TransactionType? type,
    DateTime? createdAt,
  }) {
    return AdhocTransaction(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}