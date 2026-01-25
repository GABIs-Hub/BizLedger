import 'package:isar/isar.dart';

part 'product.g.dart';

@collection
class Product {
  Id id = Isar.autoIncrement; // Auto-incrementing ID for Isar

  late String name;
  late double price;
  late int quantity;
  late int threshold; // Low stock warning threshold
  late String category;

  @Index()
  late DateTime createdAt;

  late DateTime updatedAt;

  // For Supabase sync
  String? supabaseId; // UUID from Supabase
  late bool isSynced;

  // Constructor
  Product({
    required this.name,
    required this.price,
    required this.quantity,
    required this.threshold,
    this.category = 'General',
    this.supabaseId,
    this.isSynced = false,
  }) {
    this.createdAt = DateTime.now();
    this.updatedAt = DateTime.now();
    this.isSynced = isSynced ?? false;
  }

  // Empty constructor for Isar
  Product.empty();

  // Check if product is low on stock
  bool get isLowStock => quantity <= threshold;

  // Check if product is out of stock
  bool get isOutOfStock => quantity <= 0;

  // Reduce stock when sold
  void reduceStock(int amount) {
    if (amount > quantity) {
      throw Exception('Not enough stock available');
    }
    quantity -= amount;
    updatedAt = DateTime.now();
    isSynced = false; // Mark as needing sync
  }

  // Add stock (for restocking)
  void addStock(int amount) {
    quantity += amount;
    updatedAt = DateTime.now();
    isSynced = false;
  }

  // Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': supabaseId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'threshold': threshold,
      'category': category,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Create from JSON (from Supabase)
  factory Product.fromJson(Map<String, dynamic> json) {
    final product = Product(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
      threshold: json['threshold'] as int,
      category: json['category'] as String? ?? 'General',
      supabaseId: json['id'] as String?,
      isSynced: true,
    );

    // Manually set dates if they exist
    if (json['created_at'] != null) {
      product.createdAt = DateTime.parse(json['created_at'] as String);
    }
    if (json['updated_at'] != null) {
      product.updatedAt = DateTime.parse(json['updated_at'] as String);
    }

    return product;
  }

  // Copy with method for updates
  Product copyWith({
    String? name,
    double? price,
    int? quantity,
    int? threshold,
    String? category,
    String? supabaseId,
    bool? isSynced,
  }) {
    final product = Product(
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      threshold: threshold ?? this.threshold,
      category: category ?? this.category,
      supabaseId: supabaseId ?? this.supabaseId,
      isSynced: isSynced ?? this.isSynced,
    );

    product.id = this.id;
    product.createdAt = this.createdAt;
    product.updatedAt = DateTime.now();

    return product;
  }
}