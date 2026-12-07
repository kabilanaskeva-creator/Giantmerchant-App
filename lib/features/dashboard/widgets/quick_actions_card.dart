import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/components/ant_card.dart';

/// Four-column Ant Design action card: New Order, Add Customer, Customers, My Orders.
class QuickActionsCard extends StatelessWidget {
  const QuickActionsCard({
    super.key,
    required this.onNewOrderTap,
    required this.onAddCustomerTap,
    required this.onCustomersTap,
    required this.onMyOrdersTap,
  });

  final VoidCallback onNewOrderTap;
  final VoidCallback onAddCustomerTap;
  final VoidCallback onCustomersTap;
  final VoidCallback onMyOrdersTap;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      borderRadius: AppSpacing.radiusXl,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      child: Row(
        children: [
          _QuickActionItem(
            icon: Icons.note_add_outlined,
            label: AppStrings.newOrder,
            onTap: onNewOrderTap,
          ),
          _QuickActionItem(
            icon: Icons.person_add_outlined,
            label: AppStrings.addCustomer,
            onTap: onAddCustomerTap,
          ),
          _QuickActionItem(
            icon: Icons.group_outlined,
            label: AppStrings.customers,
            onTap: onCustomersTap,
          ),
          _QuickActionItem(
            icon: Icons.list_alt_outlined,
            label: AppStrings.myOrders,
            onTap: onMyOrdersTap,
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        splashColor: AppColors.brandGoldSurface,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.brandForestGreen,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: AppColors.brandGoldBorder,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  color: AppColors.brandGoldLight,
                  size: 22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.colorTextBody,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
