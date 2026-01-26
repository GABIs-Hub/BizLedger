import 'package:isar/isar.dart';

part 'sale.g.dart';

@collection
class Sale {
  Id id = Isar.autoIncrement;

  late DateTime date;
  late double total;
  late String paymentType;

  String? customerName;

  late DateTime createdAt;
  late bool isSynced;
  String? supabaseId;

  late List<SaleItemData> items;

  Sale({
    required this.total,
    required this.paymentType,
    required this.items,
    this.customerName,
    DateTime? date,
    this.isSynced = false,
    this.supabaseId,
  }) {
    this.date = date ?? DateTime.now();
    createdAt = DateTime.now();
  }

  Sale.empty();

  bool get isCredit => paymentType == 'credit';

  Map<String, dynamic> toJson() {
    return {
      'id': supabaseId,
      'date': date.toIso8601String(),
      'total': total,
      'payment_type': paymentType,
      'customer_name': customerName,
      'created_at': createdAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory Sale.fromJson(Map<String, dynamic> json) {
    final sale = Sale(
      total: (json['total'] as num).toDouble(),
      paymentType: json['payment_type'] as String,
      items: (json['items'] as List)
          .map((item) => SaleItemData.fromJson(item as Map<String, dynamic>))
          .toList(),
      customerName: json['customer_name'] as String?,
      date: DateTime.parse(json['date'] as String),
      isSynced: true,
      supabaseId: json['id'] as String?,
    );

    if (json['created_at'] != null) {
      sale.createdAt = DateTime.parse(json['created_at'] as String);
    }

    return sale;
  }
}

@embedded
class SaleItemData {
  late int productId;
  late String productName;
  late int quantity;
  late double price;

  SaleItemData({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  SaleItemData.empty();

  double get subtotal => quantity * price;

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'price': price,
    };
  }

  factory SaleItemData.fromJson(Map<String, dynamic> json) {
    return SaleItemData(
      productId: json['product_id'] as int,
      productName: json['product_name'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
    );
  }
}