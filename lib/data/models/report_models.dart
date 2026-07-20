/// lib/data/models/report_models.dart
class DailyAmount {
  final DateTime date;
  final double amount;

  const DailyAmount({
    required this.date,
    required this.amount,
  });
}

/// One product's aggregated sales performance within a date range.
/// `quantitySold` doubles as the "stock usage rate" figure from SRS §3.7 —
/// units sold per product over the period, which is the only concrete,
/// data-backed definition of "usage rate" this schema actually supports.
class ProductSalesSummary {
  final String productName;
  final int quantitySold;
  final double revenue;

  const ProductSalesSummary({
    required this.productName,
    required this.quantitySold,
    required this.revenue,
  });
}

/// One expense category's aggregated total within a date range —
/// feeds the expense breakdown pie chart.
class CategoryAmount {
  final String category;
  final double amount;

  const CategoryAmount({
    required this.category,
    required this.amount,
  });
}