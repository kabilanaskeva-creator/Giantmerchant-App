import 'product_model.dart';

/// Product-level breakdown of earned incentives for a selected period.
class IncentiveProductBreakdown {
  const IncentiveProductBreakdown({
    required this.product,
    required this.quantitySold,
    required this.earnedAmount,
  });

  final ProductModel product;
  final int quantitySold;
  final double earnedAmount;
}

/// Aggregated incentive total for a single salesperson over a week or month.
class SalespersonIncentiveSummary {
  const SalespersonIncentiveSummary({
    required this.id,
    required this.name,
    required this.earnedAmount,
    required this.orderCount,
    required this.unitCount,
    this.isCurrentUser = false,
    this.productBreakdowns = const [],
  });

  final String id;
  final String name;
  final double earnedAmount;
  final int orderCount;
  final int unitCount;
  final bool isCurrentUser;
  final List<IncentiveProductBreakdown> productBreakdowns;

  String get initial =>
      name.trim().isNotEmpty ? name.trim().substring(0, 1).toUpperCase() : '?';
}
