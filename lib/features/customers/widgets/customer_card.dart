import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer_model.dart';
import '../../../shared/components/ant_card.dart';
import '../../../shared/components/ant_tag.dart';

/// Ant Design customer directory card with quick order and payment actions.
class CustomerCard extends StatelessWidget {
  const CustomerCard({
    super.key,
    required this.customer,
    required this.ordersCount,
    required this.outstandingAmount,
    required this.onNewOrder,
    required this.onCollectPayment,
    this.onTap,
  });

  final CustomerModel customer;
  final int ordersCount;
  final double outstandingAmount;
  final VoidCallback onNewOrder;
  final VoidCallback onCollectPayment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      onTap: onTap,
      borderRadius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.brandGoldSurface,
                child: Text(
                  customer.initial,
                  style: const TextStyle(
                    color: AppColors.brandGoldDeep,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.shopName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      customer.contactName.isNotEmpty
                          ? '${customer.contactName} • ${customer.phone}'
                          : customer.phone,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.colorTextSecondary,
                      ),
                    ),
                    if (customer.address.isNotEmpty ||
                        customer.city.isNotEmpty ||
                        customer.pinCode.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (customer.address.isNotEmpty) customer.address,
                          if (customer.city.isNotEmpty) customer.city,
                          if (customer.pinCode.isNotEmpty) customer.pinCode,
                        ].join(', '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.colorTextTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AntTag(
                    label: customer.tier.label,
                    tone: AntTag.toneForTier(customer.tier),
                  ),
                  const SizedBox(height: 4),
                  AntTag(
                    label: customer.beat,
                    tone: AntTagTone.gold,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Orders: $ordersCount   •   Due: ${AppFormatters.formatCurrency(outstandingAmount)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.colorTextSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCollectPayment,
                  icon: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 16,
                  ),
                  label: const Text('Collect'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.colorSuccess,
                    side:
                        const BorderSide(color: AppColors.colorSuccessBorder),
                    backgroundColor: AppColors.colorSuccessBg,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onNewOrder,
                  icon: const Icon(Icons.note_add_outlined, size: 16),
                  label: const Text('New Order'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandBlack,
                    foregroundColor: AppColors.brandGoldLight,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
