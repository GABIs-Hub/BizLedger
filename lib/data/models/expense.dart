import 'package:isar/isar.dart';

part 'expense.g.dart';

@collection
class Expense {
  Id id = Isar.autoIncrement;

  late double amount;
  late String category;
  late DateTime date;

  String? description;  // Optional notes
  String? paymentMethod;  // 'cash', 'transfer', 'credit'

  late DateTime createdAt;
  late bool isSynced;
  String? supabaseId;

  Expense({
    required this.amount,
    required this.category,
    this.description,
    this.paymentMethod,
    this.isSynced = false,
    this.supabaseId,
  }) {
    date = DateTime.now();
    createdAt = DateTime.now();
  }

  Expense.empty();

  // Convert to JSON for Supabase sync
  Map<String, dynamic> toJson() {
    return {
      'id': supabaseId,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'payment_method': paymentMethod,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory Expense.fromJson(Map<String, dynamic> json) {
    final expense = Expense(
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      description: json['description'] as String?,
      paymentMethod: json['payment_method'] as String?,
      isSynced: true,
      supabaseId: json['id'] as String?,
    );

    if (json['date'] != null) {
      expense.date = DateTime.parse(json['date'] as String);
    }
    if (json['created_at'] != null) {
      expense.createdAt = DateTime.parse(json['created_at'] as String);
    }

    return expense;
  }
}