import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/components/ant_card.dart';

/// Two-column Dashboard summary strip displaying current month's Incentive
/// earned (`My Incentives`) and direct entry into `Incentive Ranking`.
class DashboardIncentiveCard extends StatelessWidget {
  const DashboardIncentiveCard({
    super.key,
    required this.monthLabel,
    required this.earnedAmount,
    required this.onIncentiveTap,
    required this.onRankingTap,
  });

  final String monthLabel;
  final double earnedAmount;
  final VoidCallback onIncentiveTap;
  final VoidCallback onRankingTap;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      borderRadius: AppSpacing.radiusXl,
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                key: const Key('dashboard_incentive_card'),
                onTap: onIncentiveTap,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppSpacing.radiusXl),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.colorSuccessBg,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.card_giftcard_rounded,
                          size: 20,
                          color: AppColors.colorSuccess,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Incentive · $monthLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.colorTextSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppFormatters.formatCurrency(earnedAmount),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.colorSuccess,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: AppColors.colorSplit,
            ),
            Expanded(
              child: InkWell(
                key: const Key('dashboard_ranking_card'),
                onTap: onRankingTap,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(AppSpacing.radiusXl),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.brandGoldSurface,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: AppColors.brandGoldBorder),
                        ),
                        child: const Icon(
                          Icons.emoji_events_outlined,
                          size: 20,
                          color: AppColors.brandGoldDeep,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Ranking',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.colorTextSecondary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brandGoldDeep,
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: AppColors.brandGoldDeep,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
