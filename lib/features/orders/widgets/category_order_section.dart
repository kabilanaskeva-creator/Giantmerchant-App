import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../models/customer_model.dart';
import '../../../models/product_model.dart';
import '../../../shared/components/ant_card.dart';
import '../../../shared/components/ant_tag.dart';
import 'catalog_product_card.dart';

/// Collapsible category accordion holding inline [CatalogProductCard] entries
/// and an "N added" pill badge matching the New Sales Order catalog design.
class CategoryOrderSection extends StatefulWidget {
  const CategoryOrderSection({
    super.key,
    required this.categoryName,
    required this.products,
    required this.customerTier,
    required this.quantities,
    required this.customRates,
    required this.lowestPriceForProduct,
    required this.onQuantityChanged,
    required this.onRateChanged,
    this.showSku = true,
    this.initiallyExpanded = true,
  });

  final String categoryName;
  final List<ProductModel> products;
  final CustomerTier customerTier;
  final Map<String, int> quantities;
  final Map<String, double> customRates;
  final double Function(ProductModel product) lowestPriceForProduct;
  final void Function(ProductModel product, int quantity) onQuantityChanged;
  final void Function(ProductModel product, double rate) onRateChanged;
  final bool showSku;
  final bool initiallyExpanded;

  @override
  State<CategoryOrderSection> createState() => _CategoryOrderSectionState();
}

class _CategoryOrderSectionState extends State<CategoryOrderSection> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final addedInCategory = widget.products
        .where((p) => (widget.quantities[p.id] ?? 0) > 0)
        .length;

    return AntCard(
      borderRadius: 12,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    size: 20,
                    color: AppColors.colorTextSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          widget.categoryName,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorText,
                          ),
                        ),
                        Text(
                          '${widget.products.length} products',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (addedInCategory > 0)
                    AntTag(
                      label: '$addedInCategory added',
                      tone: AntTagTone.warning,
                    ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Column(
                children: widget.products.map((product) {
                  final qty = widget.quantities[product.id] ?? 0;
                  final lowestLimit = widget.lowestPriceForProduct(product);
                  final rate =
                      widget.customRates[product.id] ?? product.sellingPrice;
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: CatalogProductCard(
                      product: product,
                      customerTier: widget.customerTier,
                      quantity: qty,
                      rate: rate,
                      lowestAllowedRate: lowestLimit,
                      showSku: widget.showSku,
                      onQuantityChanged: (newQty) =>
                          widget.onQuantityChanged(product, newQty),
                      onRateChanged: (newRate) =>
                          widget.onRateChanged(product, newRate),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
