import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import 'incentive_ranking_screen.dart';

/// Displays the salesperson's earned incentives (calculated from e-invoiced
/// orders) by Week or Month, with a product breakdown and per-unit rate table.
class MyIncentivesScreen extends StatefulWidget {
  const MyIncentivesScreen({super.key});

  @override
  State<MyIncentivesScreen> createState() => _MyIncentivesScreenState();
}

class _MyIncentivesScreenState extends State<MyIncentivesScreen> {
  bool _isMonthMode = true;
  int _weekOffset = 0;
  int _monthOffset = 0;

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final range = _isMonthMode
        ? service.monthRangeForOffset(_monthOffset)
        : service.weekRangeForOffset(_weekOffset);
    final summary = service.currentEmployeeIncentiveInRange(range);
    final products = service.products;
    final incentivizedProducts =
        products.where((p) => p.incentivePerUnit > 0).toList();

    final periodLabel = _isMonthMode
        ? AppFormatters.formatMonthYear(range.start)
        : '${AppFormatters.formatDayShortMonth(range.start)} – ${AppFormatters.formatReadableDate(range.end)}';

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: const GiantMerchantsAppBar(
        title: 'My Incentives',
        showLogo: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Top Incentive Ranking entry banner
          AntCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const IncentiveRankingScreen(),
              ),
            ),
            backgroundColor: AppColors.colorSuccessBg,
            borderColor: AppColors.colorSuccessBorder,
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              key: const Key('my_incentives_ranking_banner'),
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emoji_events_outlined,
                    size: 20,
                    color: AppColors.colorSuccess,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Incentive ranking',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Week wise and month wise',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.colorTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.colorTextSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Week | Month segmented switch
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.colorBorderSecondary),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _PeriodModeButton(
                    key: const Key('my_incentives_week_tab'),
                    label: 'Week',
                    selected: !_isMonthMode,
                    onTap: () => setState(() => _isMonthMode = false),
                  ),
                ),
                Expanded(
                  child: _PeriodModeButton(
                    key: const Key('my_incentives_month_tab'),
                    label: 'Month',
                    selected: _isMonthMode,
                    onTap: () => setState(() => _isMonthMode = true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Period Selector box
          AntCard(
            borderRadius: AppSpacing.radiusMd,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() {
                    if (_isMonthMode) {
                      _monthOffset--;
                    } else {
                      _weekOffset--;
                    }
                  }),
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.brandForestGreen,
                  ),
                ),
                Expanded(
                  child: Text(
                    periodLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: (_isMonthMode ? _monthOffset < 0 : _weekOffset < 0)
                      ? () => setState(() {
                            if (_isMonthMode) {
                              _monthOffset++;
                            } else {
                              _weekOffset++;
                            }
                          })
                      : null,
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: (_isMonthMode ? _monthOffset < 0 : _weekOffset < 0)
                        ? AppColors.brandForestGreen
                        : AppColors.colorTextQuaternary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Incentive earned hero summary card
          AntCard(
            backgroundColor: AppColors.colorSuccessBg,
            borderColor: AppColors.colorSuccessBorder,
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              children: [
                const Text(
                  'Incentive earned',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.colorTextSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.formatCurrency(summary.earnedAmount),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.colorSuccess,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${summary.orderCount} order(s) · ${summary.unitCount} unit(s)',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.colorTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // By product breakdown table
          const Text(
            'By product',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.colorTextHeading,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AntCard(
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        'Product',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorTextSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Qty sold',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorTextSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Earned',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorTextSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18, color: AppColors.colorSplit),
                if (summary.productBreakdowns.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'No e-invoiced orders in this period yet.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.colorTextSecondary,
                      ),
                    ),
                  )
                else
                  ...List.generate(summary.productBreakdowns.length, (i) {
                    final item = summary.productBreakdowns[i];
                    return Padding(
                      padding: EdgeInsets.only(
                        top: i == 0 ? 0 : 10,
                        bottom: i == summary.productBreakdowns.length - 1
                            ? 2
                            : 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Text(
                              item.product.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.colorTextHeading,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              '${item.quantitySold} ${item.product.unit}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.colorTextBody,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              AppFormatters.formatCurrency(item.earnedAmount),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorSuccess,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Incentive per unit rates list
          Text(
            'Incentive per unit (${incentivizedProducts.length} of ${products.length} products)',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.colorTextHeading,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AntCard(
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: List.generate(incentivizedProducts.length, (i) {
                final product = incentivizedProducts[i];
                return Column(
                  children: [
                    if (i > 0)
                      const Divider(height: 1, color: AppColors.colorSplit),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.colorTextHeading,
                              ),
                            ),
                          ),
                          Text(
                            '${AppFormatters.formatCurrency(product.incentivePerUnit)} / ${product.unit}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.colorTextHeading,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodModeButton extends StatelessWidget {
  const _PeriodModeButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandGold : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? AppColors.brandDarkForestGreen
                : AppColors.colorTextSecondary,
          ),
        ),
      ),
    );
  }
}
