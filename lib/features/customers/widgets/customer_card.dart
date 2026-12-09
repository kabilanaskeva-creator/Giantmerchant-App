import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/customer_model.dart';
import '../../../shared/components/ant_card.dart';
import '../../../shared/components/ant_tag.dart';

/// Customer directory card displaying avatar, shop/contact info, beat & tier,
/// circular gold Location trigger, order/due summary, and Collect / New Order actions.
class CustomerCard extends StatelessWidget {
  const CustomerCard({
    super.key,
    required this.customer,
    this.ordersCount,
    this.dueAmount,
    this.onTap,
    this.onLocationTap,
    this.onCollectTap,
    this.onNewOrderTap,
  });

  final CustomerModel customer;
  final int? ordersCount;
  final double? dueAmount;
  final VoidCallback? onTap;
  final VoidCallback? onLocationTap;
  final VoidCallback? onCollectTap;
  final VoidCallback? onNewOrderTap;

  @override
  Widget build(BuildContext context) {
    final hasFooterActions = onCollectTap != null || onNewOrderTap != null;
    final contactMeta = [
      if (customer.contactName.trim().isNotEmpty) customer.contactName.trim(),
      if (customer.phone.trim().isNotEmpty) customer.phone.trim(),
    ].join(' • ');
    final resolvedDue = dueAmount ?? 0.0;

    return AntCard(
      borderRadius: AppSpacing.radiusLg,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: hasFooterActions
                ? const BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusLg),
                  )
                : BorderRadius.circular(AppSpacing.radiusLg),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.brandGoldSurface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.brandGoldBorder,
                        width: 1.2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      customer.twoLetterInitials,
                      style: const TextStyle(
                        color: AppColors.brandGoldDeep,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorText,
                          ),
                        ),
                        if (contactMeta.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            contactMeta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.colorTextSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 13.5,
                              color: AppColors.colorTextSecondary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                customer.beat,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.colorTextSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            AntTag(
                              label: customer.hasTier
                                  ? customer.tier.label
                                  : 'No tier',
                              tone: customer.hasTier
                                  ? AntTag.toneForTier(customer.tier)
                                  : AntTagTone.gold,
                            ),
                            if (customer.isAssigned)
                              const AntTag(
                                label: 'Assigned',
                                tone: AntTagTone.success,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (onLocationTap != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      key: Key('customer_card_location_${customer.id}'),
                      onTap: onLocationTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.brandGold,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.location_on_outlined,
                          size: 17,
                          color: AppColors.brandDarkForestGreen,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.colorTextTertiary,
                  ),
                ],
              ),
            ),
          ),
          if (hasFooterActions) ...[
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.colorSplit,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Orders: ${ordersCount ?? 0}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorTextBody,
                        ),
                      ),
                      const Text(
                        '   •   ',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.colorTextQuaternary,
                        ),
                      ),
                      Text(
                        'Due: ${AppFormatters.formatCurrency(resolvedDue)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: resolvedDue > 0.01
                              ? AppColors.colorError
                              : AppColors.colorTextBody,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (onCollectTap != null)
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: OutlinedButton.icon(
                              key: Key('customer_card_collect_${customer.id}'),
                              onPressed: onCollectTap,
                              icon: const Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 16,
                                color: AppColors.brandForestGreen,
                              ),
                              label: const Text(
                                'Record payment',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandForestGreen,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.brandForestSurface,
                                side: const BorderSide(
                                  color: AppColors.colorSuccessBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                              ),
                            ),
                          ),
                        ),
                      if (onCollectTap != null && onNewOrderTap != null)
                        const SizedBox(width: 10),
                      if (onNewOrderTap != null)
                        Expanded(
                          child: SizedBox(
                            height: 38,
                            child: ElevatedButton.icon(
                              key: Key(
                                  'customer_card_new_order_${customer.id}'),
                              onPressed: onNewOrderTap,
                              icon: const Icon(
                                Icons.post_add_rounded,
                                size: 16,
                                color: AppColors.brandGold,
                              ),
                              label: const Text(
                                'New Order',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandGoldLight,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.brandForestGreen,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
