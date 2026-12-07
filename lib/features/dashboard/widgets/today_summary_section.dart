import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/dashboard_summary_model.dart';
import '../../../shared/components/ant_card.dart';
import '../../../shared/components/ant_date_range_picker.dart';
import '../../../shared/components/ant_section_header.dart';

/// Displays the "Today" header + RangePicker pill, the full-width Orders Placed
/// summary card, and the two-column Collected / Draft orders KPI cards.
class TodaySummarySection extends StatelessWidget {
  const TodaySummarySection({
    super.key,
    required this.isToday,
    required this.selectedRange,
    required this.metrics,
    required this.onDateRangeTap,
    required this.onOrdersPlacedTap,
    required this.onCollectedTap,
    required this.onDraftOrdersTap,
  });

  final bool isToday;
  final DateTimeRange selectedRange;
  final DashboardMetrics metrics;
  final VoidCallback onDateRangeTap;
  final VoidCallback onOrdersPlacedTap;
  final VoidCallback onCollectedTap;
  final VoidCallback onDraftOrdersTap;

  @override
  Widget build(BuildContext context) {
    final placedCount = metrics.placedOrderCount;
    final ordersSubtitle =
        placedCount == 1 ? '1 order placed' : '$placedCount orders placed';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntSectionHeader(
          title: isToday ? AppStrings.today : AppStrings.selectedRange,
          trailing: AntDateRangePicker(
            range: selectedRange,
            onTap: onDateRangeTap,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AntCard(
          onTap: onOrdersPlacedTap,
          borderRadius: AppSpacing.radiusLg,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.brandForestGreen,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppColors.brandGoldLight,
                  size: 21,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppFormatters.formatCurrency(metrics.placedOrderAmount),
                      style: const TextStyle(
                        color: AppColors.colorText,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ordersSubtitle,
                      style: const TextStyle(
                        color: AppColors.colorTextSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.colorTextTertiary,
                size: 20,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _SecondaryKpiCard(
                icon: Icons.account_balance_wallet_outlined,
                iconBg: AppColors.colorSuccessBg,
                iconColor: AppColors.colorSuccess,
                valueText: AppFormatters.formatCurrency(metrics.collectedAmount),
                valueColor: AppColors.colorSuccess,
                labelText: 'Collected (${metrics.collectedCount})',
                onTap: onCollectedTap,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _SecondaryKpiCard(
                icon: Icons.edit_note_outlined,
                iconBg: AppColors.colorWarningBg,
                iconColor: AppColors.colorWarning,
                valueText: metrics.draftOrderCount.toString(),
                valueColor: AppColors.colorWarning,
                labelText: 'Draft orders',
                onTap: onDraftOrdersTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SecondaryKpiCard extends StatelessWidget {
  const _SecondaryKpiCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.valueText,
    required this.valueColor,
    required this.labelText,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String valueText;
  final Color valueColor;
  final String labelText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      onTap: onTap,
      borderRadius: AppSpacing.radiusLg,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valueText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  labelText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.colorTextSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.colorTextTertiary,
            size: 18,
          ),
        ],
      ),
    );
  }
}
