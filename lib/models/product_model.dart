import 'customer_model.dart';

/// Food product item in the Giant Merchants wholesale catalog with tier pricing.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    this.subCategory = 'Cream Cookies',
    required this.unit,
    required this.mrp,
    required this.unitPrice,
    double? sellingPrice,
    double? tier1Price,
    double? tier2Price,
    double? tier3Price,
    this.stockQuantity = 100,
    this.gstRate = 0.05,
    this.incentivePerUnit = 100.0,
  })  : sellingPrice = sellingPrice ?? unitPrice,
        tier1Price = tier1Price ?? unitPrice * 0.90,
        tier2Price = tier2Price ?? unitPrice * 0.94,
        tier3Price = tier3Price ?? unitPrice * 0.975;

  final String id;
  final String sku;
  final String name;
  final String category;
  final String subCategory;
  final String unit;
  final double mrp;
  final double unitPrice;
  final double sellingPrice;
  final double tier1Price;
  final double tier2Price;
  final double tier3Price;
  final int stockQuantity;
  final double gstRate;
  final double incentivePerUnit;

  double priceForTier(CustomerTier tier) {
    switch (tier) {
      case CustomerTier.tier1:
        return tier1Price;
      case CustomerTier.tier2:
        return tier2Price;
      case CustomerTier.tier3:
        return tier3Price;
    }
  }
}
