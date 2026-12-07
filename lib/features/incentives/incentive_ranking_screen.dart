import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../models/incentive_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/giant_merchants_bottom_nav.dart';
import '../navigation/main_shell_screen.dart';
import '../orders/new_order_screen.dart';

/// Salesperson Incentive Leaderboard supporting `Week wise` (Monday–Sunday) and
/// `Month wise` rankings, hero rank summary, stepped podium, and full list.
class IncentiveRankingScreen extends StatefulWidget {
  const IncentiveRankingScreen({
    super.key,
    this.initialWeekWise = true,
  });

  final bool initialWeekWise;

  @override
  State<IncentiveRankingScreen> createState() => _IncentiveRankingScreenState();
}

class _IncentiveRankingScreenState extends State<IncentiveRankingScreen> {
  late bool _isWeekWise;
  int _weekOffset = 0;
  int _monthOffset = 0;

  @override
  void initState() {
    super.initState();
    _isWeekWise = widget.initialWeekWise;
  }

  String _periodTitle() {
    if (_isWeekWise) {
      if (_weekOffset == 0) return 'This week';
      if (_weekOffset == -1) return 'Last week';
      return '${_weekOffset.abs()} weeks ago';
    }
    if (_monthOffset == 0) return 'This month';
    if (_monthOffset == -1) return 'Last month';
    return '${_monthOffset.abs()} months ago';
  }

  String _emptyDescription() {
    if (_isWeekWise) {
      if (_weekOffset == 0) return 'No incentives earned this week';
      if (_weekOffset == -1) return 'No incentives earned last week';
      return 'No incentives earned in this week';
    }
    if (_monthOffset == 0) return 'No incentives earned this month';
    if (_monthOffset == -1) return 'No incentives earned last month';
    return 'No incentives earned in this month';
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final range = _isWeekWise
        ? service.weekRangeForOffset(_weekOffset)
        : service.monthRangeForOffset(_monthOffset);
    final leaderboard = service.incentiveLeaderboardForRange(range);
    final totalIncentives = leaderboard.fold<double>(
      0.0,
      (sum, entry) => sum + entry.earnedAmount,
    );
    final myIndex = leaderboard.indexWhere((e) => e.isCurrentUser);
    final myRank = myIndex == -1 ? 1 : myIndex + 1;

    final rangeSubtitle = _isWeekWise
        ? '${AppFormatters.formatDayShortMonth(range.start)} – ${AppFormatters.formatReadableDate(range.end)}'
        : AppFormatters.formatMonthYear(range.start);

    final canGoForward = _isWeekWise ? _weekOffset < 0 : _monthOffset < 0;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: const GiantMerchantsAppBar(
        title: 'Incentive Ranking',
        showLogo: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Week wise | Month wise toggle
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
                  child: _RankingModeTab(
                    key: const Key('ranking_week_wise_tab'),
                    label: 'Week wise',
                    selected: _isWeekWise,
                    onTap: () => setState(() => _isWeekWise = true),
                  ),
                ),
                Expanded(
                  child: _RankingModeTab(
                    key: const Key('ranking_month_wise_tab'),
                    label: 'Month wise',
                    selected: !_isWeekWise,
                    onTap: () => setState(() => _isWeekWise = false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Period navigator bar (< This week >)
          AntCard(
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                _PeriodArrowButton(
                  key: const Key('ranking_period_prev_btn'),
                  icon: Icons.chevron_left_rounded,
                  enabled: true,
                  onTap: () => setState(() {
                    if (_isWeekWise) {
                      _weekOffset--;
                    } else {
                      _monthOffset--;
                    }
                  }),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: AppColors.brandGoldDeep,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _periodTitle(),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.colorTextHeading,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rangeSubtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.colorTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _PeriodArrowButton(
                  key: const Key('ranking_period_next_btn'),
                  icon: Icons.chevron_right_rounded,
                  enabled: canGoForward,
                  onTap: () => setState(() {
                    if (_isWeekWise) {
                      _weekOffset++;
                    } else {
                      _monthOffset++;
                    }
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          if (leaderboard.isEmpty) ...[
            AntCard(
              borderRadius: AppSpacing.radiusLg,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: AntEmptyState(description: _emptyDescription()),
            ),
          ] else ...[
            // Dark Hero Card with Total incentives & Your rank
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.heroDarkBg, AppColors.heroDarkGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.brandGoldBorder.withValues(alpha: 0.35),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22043B29),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total incentives',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.colorTextOnDarkMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppFormatters.formatCurrency(totalIncentives),
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandGold,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${leaderboard.length} ${leaderboard.length == 1 ? 'salesperson' : 'salespersons'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.colorTextOnDarkSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandGold,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Your rank',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandDarkForestGreen,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '#$myRank',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDarkForestGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Podium card
            AntCard(
              borderRadius: AppSpacing.radiusLg,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: _LeaderboardPodium(entries: leaderboard),
            ),
            const SizedBox(height: AppSpacing.md),

            const Padding(
              padding: EdgeInsets.only(left: 2, bottom: AppSpacing.xs),
              child: Text(
                'ALL SALESPERSONS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                  color: AppColors.colorTextSecondary,
                ),
              ),
            ),
            ...List.generate(leaderboard.length, (i) {
              final entry = leaderboard[i];
              final rank = i + 1;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: i == leaderboard.length - 1 ? 0 : AppSpacing.sm,
                ),
                child: AntCard(
                  borderRadius: AppSpacing.radiusLg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: rank == 1
                              ? AppColors.brandGold
                              : AppColors.brandForestSurface,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$rank',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: rank == 1
                                ? AppColors.brandDarkForestGreen
                                : AppColors.colorTextHeading,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    entry.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.colorTextHeading,
                                    ),
                                  ),
                                ),
                                if (entry.isCurrentUser) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.brandGold,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      'You',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brandDarkForestGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${entry.orderCount} ${entry.orderCount == 1 ? 'order' : 'orders'} · ${entry.unitCount} units',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.colorTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppFormatters.formatCurrency(entry.earnedAmount),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.colorSuccess,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
          const SizedBox(height: AppSpacing.md),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppColors.colorTextSecondary,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Ranked by incentive earned on e-invoiced orders. Weeks run Monday to Sunday.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.colorTextSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: GiantMerchantsBottomNav(
        selectedIndex: -1,
        onSelectTab: (index) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(
              builder: (_) => MainShellScreen(initialTabIndex: index),
            ),
            (route) => false,
          );
        },
        onNewOrderTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NewOrderScreen()),
        ),
      ),
    );
  }
}

class _RankingModeTab extends StatelessWidget {
  const _RankingModeTab({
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

class _PeriodArrowButton extends StatelessWidget {
  const _PeriodArrowButton({
    super.key,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled ? AppColors.brandGoldSurface : AppColors.colorBgLayout,
          shape: BoxShape.circle,
          border: Border.all(
            color: enabled ? AppColors.brandGoldBorder : AppColors.colorSplit,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? AppColors.brandForestGreen
              : AppColors.colorTextQuaternary,
        ),
      ),
    );
  }
}

class _LeaderboardPodium extends StatelessWidget {
  const _LeaderboardPodium({required this.entries});

  final List<SalespersonIncentiveSummary> entries;

  @override
  Widget build(BuildContext context) {
    final first = entries[0];
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (second != null)
          Expanded(
            child: _PodiumColumn(
              entry: second,
              rank: 2,
              blockHeight: 54,
              isTopRank: false,
            ),
          )
        else
          const Spacer(),
        const SizedBox(width: 8),
        Expanded(
          child: _PodiumColumn(
            entry: first,
            rank: 1,
            blockHeight: 74,
            isTopRank: true,
          ),
        ),
        const SizedBox(width: 8),
        if (third != null)
          Expanded(
            child: _PodiumColumn(
              entry: third,
              rank: 3,
              blockHeight: 42,
              isTopRank: false,
            ),
          )
        else
          const Spacer(),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.entry,
    required this.rank,
    required this.blockHeight,
    required this.isTopRank,
  });

  final SalespersonIncentiveSummary entry;
  final int rank;
  final double blockHeight;
  final bool isTopRank;

  @override
  Widget build(BuildContext context) {
    final displayName =
        entry.isCurrentUser ? '${entry.name} (you)' : entry.name;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.workspace_premium_rounded,
          size: isTopRank ? 24 : 20,
          color: isTopRank ? const Color(0xFFD97706) : const Color(0xFF94A3B8),
        ),
        const SizedBox(height: 2),
        Container(
          width: isTopRank ? 52 : 44,
          height: isTopRank ? 52 : 44,
          decoration: BoxDecoration(
            color: isTopRank
                ? AppColors.brandGold
                : AppColors.brandGoldSurface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isTopRank
                  ? AppColors.brandGoldDeep
                  : AppColors.brandGoldBorder,
              width: isTopRank ? 2 : 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            entry.initial,
            style: TextStyle(
              fontSize: isTopRank ? 18 : 15,
              fontWeight: FontWeight.w800,
              color: AppColors.brandDarkForestGreen,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.colorTextHeading,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          AppFormatters.formatCurrency(entry.earnedAmount),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.colorSuccess,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: blockHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: isTopRank
                ? AppColors.brandGold
                : AppColors.brandGoldSurface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: TextStyle(
              fontSize: isTopRank ? 20 : 17,
              fontWeight: FontWeight.w800,
              color: AppColors.brandDarkForestGreen,
            ),
          ),
        ),
      ],
    );
  }
}
