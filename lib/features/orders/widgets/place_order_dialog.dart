import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';

/// Ant Design style confirmation dialog shown when tapping `Place Order`.
class PlaceOrderDialog extends StatelessWidget {
  const PlaceOrderDialog({
    super.key,
    required this.stagedOrder,
  });

  final StagedOrderModel stagedOrder;

  static Future<bool> show(
    BuildContext context, {
    required StagedOrderModel stagedOrder,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => PlaceOrderDialog(stagedOrder: stagedOrder),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final total = AppFormatters.formatCurrency(stagedOrder.totalAmount);
    final productCount = stagedOrder.items.length;

    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.error_rounded,
                  color: Color(0xFFFAAD14),
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Place this order?',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: Text(
                '${stagedOrder.customer.shopName} · $productCount products · $total. '
                'The order goes to the office – you will see when it is out for delivery and when the invoice is made.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.colorTextBody,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.colorTextBody,
                    side: const BorderSide(color: AppColors.colorBorder),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandGoldLight,
                    foregroundColor: AppColors.brandBlack,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Place Order',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
