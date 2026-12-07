import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/dashboard_summary_model.dart';
import '../../../models/payment_model.dart';
import '../../../shared/components/ant_card.dart';
import '../../../shared/components/ant_empty_state.dart';
import '../../../shared/components/ant_section_header.dart';
import '../../../shared/components/ant_tag.dart';

/// Displays daily breakdown cards for placed orders & payments, or the exact
/// Ant Design simple inbox empty state when there is no activity in range.
class DayByDaySection extends StatelessWidget {
  const DayByDaySection({
    super.key,
    required this.summaries,
    this.showResetDateAction = false,
    this.onResetToToday,
  });

  final List<DailyActivitySummary> summaries;
  final bool showResetDateAction;
  final VoidCallback? onResetToToday;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntSectionHeader(
          title: AppStrings.dayByDay,
          trailing: showResetDateAction && onResetToToday != null
              ? TextButton(
                  onPressed: onResetToToday,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.brandForestGreen,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 32),
                  ),
                  child: const Text(
                    'Reset to Today',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (summaries.isEmpty)
          const AntCard(
            borderRadius: AppSpacing.radiusXl,
            padding: EdgeInsets.zero,
            child: AntEmptyState(
              description: AppStrings.emptyDayByDay,
            ),
          )
        else
          Column(
            children: summaries
                .map(
                  (summary) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _DailySummaryCard(summary: summary),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _DailySummaryCard extends StatelessWidget {
  const _DailySummaryCard({required this.summary});

  final DailyActivitySummary summary;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      borderRadius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppFormatters.formatReadableDate(summary.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.colorTextHeading,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  if (summary.placedOrders.isNotEmpty)
                    AntTag(
                      label:
                          '${summary.placedOrders.length} ${summary.placedOrders.length == 1 ? 'Order' : 'Orders'}',
                      tone: AntTagTone.gold,
                    ),
                  if (summary.placedOrders.isNotEmpty &&
                      summary.payments.isNotEmpty)
                    const SizedBox(width: 6),
                  if (summary.payments.isNotEmpty)
                    AntTag(
                      label:
                          '${summary.payments.length} ${summary.payments.length == 1 ? 'Payment' : 'Payments'}',
                      tone: AntTagTone.success,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 8),
          for (final order in summary.placedOrders)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 16,
                    color: AppColors.brandForestGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${order.orderNumber} • ${order.customer.shopName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.colorTextBody,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppFormatters.formatCurrency(order.totalAmount),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorText,
                    ),
                  ),
                ],
              ),
            ),
          for (final payment in summary.payments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 16,
                    color: AppColors.colorSuccess,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${payment.receiptNumber} • ${payment.customer.shopName} (${payment.mode.label})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.colorTextBody,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppFormatters.formatCurrency(payment.amount),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorSuccess,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
