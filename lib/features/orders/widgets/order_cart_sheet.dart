import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer_model.dart';
import '../../../models/order_model.dart';
import '../../../shared/components/ant_empty_state.dart';
import '../../../shared/components/ant_tag.dart';

/// Bottom sheet opened when tapping the AppBar shopping cart on [TakeOrderScreen].
/// Shows ordered product types, item counts, per-item breakdown, order total,
/// and a primary `Take Order` action button.
class OrderCartSheet extends StatelessWidget {
  const OrderCartSheet({
    super.key,
    required this.customer,
    required this.items,
    required this.isBlockedByPriceLimit,
    required this.onQuantityChanged,
    required this.onTakeOrder,
  });

  final CustomerModel customer;
  final List<OrderItemModel> items;
  final bool isBlockedByPriceLimit;
  final void Function(String productId, int newQuantity) onQuantityChanged;
  final VoidCallback onTakeOrder;

  @override
  Widget build(BuildContext context) {
    final totalUnits = items.fold<int>(0, (sum, item) => sum + item.quantity);
    final subtotal =
        items.fold<double>(0.0, (sum, item) => sum + item.lineSubtotal);
    final totalGst =
        items.fold<double>(0.0, (sum, item) => sum + item.gstAmount);
    final grandTotal =
        items.fold<double>(0.0, (sum, item) => sum + item.lineTotal);
    final productTypes = <String>{
      for (final item in items) item.product.category,
    };

    final maxListHeight = MediaQuery.of(context).size.height * 0.42;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.colorBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.brandForestSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    size: 19,
                    color: AppColors.brandForestGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order Cart',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                      Text(
                        customer.shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.colorTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.colorTextSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.brandGoldSurface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.brandGoldBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      label: 'Product Types',
                      value: '${items.length}',
                      subValue: productTypes.isEmpty
                          ? '0 categories'
                          : '${productTypes.length} ${productTypes.length == 1 ? 'category' : 'categories'}',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 32,
                    color: AppColors.brandGoldBorder,
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      label: 'Total Items',
                      value: '$totalUnits',
                      subValue: totalUnits == 1 ? '1 unit' : '$totalUnits units',
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 32,
                    color: AppColors.brandGoldBorder,
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      label: 'Order Total',
                      value: AppFormatters.formatCurrency(grandTotal),
                      subValue: 'incl. GST',
                      highlight: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: AntEmptyState(
                  description:
                      'Your cart is empty. Add product quantities to start an order.',
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxListHeight),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final typeLabel = item.product.subCategory.trim().isNotEmpty
                        ? '${item.product.category} · ${item.product.subCategory}'
                        : item.product.category;
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.colorBgLayout,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.colorSplit),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.colorTextHeading,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    AntTag(
                                      label: typeLabel,
                                      tone: AntTagTone.success,
                                    ),
                                    Text(
                                      '${item.quantity} ${item.product.unit} × ${AppFormatters.formatCurrency(item.effectiveRate)}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.colorTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                AppFormatters.formatCurrency(item.lineTotal),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.colorText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              _CompactQtyStepper(
                                quantity: item.quantity,
                                onDecrement: () => onQuantityChanged(
                                  item.product.id,
                                  item.quantity - 1,
                                ),
                                onIncrement: () => onQuantityChanged(
                                  item.product.id,
                                  item.quantity + 1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            if (isBlockedByPriceLimit)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    AntTag(
                      label: 'Lowest Price Alert',
                      tone: AntTagTone.error,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Price below Tier limit — raise rate to continue',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorError,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (items.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Subtotal ${AppFormatters.formatCurrency(subtotal)} · GST ${AppFormatters.formatCurrency(totalGst)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.colorTextSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppFormatters.formatCurrency(grandTotal),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandForestGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                key: const Key('cart_sheet_take_order_btn'),
                onPressed: (items.isEmpty || isBlockedByPriceLimit)
                    ? null
                    : onTakeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandForestGreen,
                  disabledBackgroundColor: AppColors.colorSplit,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: AppColors.colorTextQuaternary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 18,
                      color: (items.isEmpty || isBlockedByPriceLimit)
                          ? AppColors.colorTextQuaternary
                          : AppColors.brandGoldLight,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Take Order',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.subValue,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String subValue;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.colorTextSecondary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: highlight
                    ? AppColors.brandForestGreen
                    : AppColors.colorTextHeading,
              ),
            ),
          ),
          Text(
            subValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.colorTextTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactQtyStepper extends StatelessWidget {
  const _CompactQtyStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.colorBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(6),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              child: Icon(
                Icons.remove_rounded,
                size: 14,
                color: AppColors.colorTextBody,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.colorTextHeading,
              ),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(6),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              child: Icon(
                Icons.add_rounded,
                size: 14,
                color: AppColors.brandForestGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
