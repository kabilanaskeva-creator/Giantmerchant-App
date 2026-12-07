import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../shared/components/ant_card.dart';
import '../../../shared/components/ant_tag.dart';

/// Compact Ant Design order list card matching the My Orders layout:
/// leading status icon tile, store name + `ORD-00001 · dd/MM/yyyy · N items`,
/// and right-aligned total + status pill.
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
  });

  final OrderModel order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final _StatusVisual visual = _visualForStatus(order.status);
    final qty = order.totalQuantity;
    final itemsLabel = qty == 1 ? '1 item' : '$qty items';

    return AntCard(
      onTap: onTap,
      borderRadius: AppSpacing.radiusLg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: visual.iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(
              visual.icon,
              size: 21,
              color: visual.iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customer.shopName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${order.orderNumber} · ${AppFormatters.formatSlashDate(order.createdAt)} · $itemsLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.formatCurrency(order.totalAmount),
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.colorText,
                ),
              ),
              const SizedBox(height: 5),
              AntTag(
                label: order.status.label,
                tone: visual.tagTone,
              ),
            ],
          ),
        ],
      ),
    );
  }

  _StatusVisual _visualForStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.sent:
        return const _StatusVisual(
          icon: Icons.send_outlined,
          iconBg: AppColors.brandGoldSurface,
          iconColor: AppColors.brandForestGreen,
          tagTone: AntTagTone.gold,
        );
      case OrderStatus.draft:
        return const _StatusVisual(
          icon: Icons.edit_note_outlined,
          iconBg: AppColors.colorWarningBg,
          iconColor: AppColors.colorWarning,
          tagTone: AntTagTone.warning,
        );
      case OrderStatus.outForDelivery:
        return const _StatusVisual(
          icon: Icons.directions_car_outlined,
          iconBg: AppColors.colorWarningBg,
          iconColor: AppColors.colorWarning,
          tagTone: AntTagTone.warning,
        );
      case OrderStatus.invoice:
        return const _StatusVisual(
          icon: Icons.receipt_long_outlined,
          iconBg: AppColors.colorSuccessBg,
          iconColor: AppColors.colorSuccess,
          tagTone: AntTagTone.success,
        );
    }
  }
}

class _StatusVisual {
  const _StatusVisual({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.tagTone,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final AntTagTone tagTone;
}
