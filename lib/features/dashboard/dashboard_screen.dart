import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_date_range_dialog.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/giant_merchants_drawer.dart';
import '../customers/add_customer_screen.dart';
import '../customers/customers_screen.dart';
import '../incentives/incentive_ranking_screen.dart';
import '../incentives/my_incentives_screen.dart';
import '../incentives/widgets/dashboard_incentive_card.dart';
import '../notifications/notifications_screen.dart';
import '../orders/my_orders_screen.dart';
import '../orders/new_order_screen.dart';
import '../payments/collected_payments_screen.dart';
import '../profile/profile_screen.dart';
import 'widgets/day_by_day_section.dart';
import 'widgets/greeting_hero_card.dart';
import 'widgets/quick_actions_card.dart';
import 'widgets/today_summary_section.dart';

/// Primary Home Dashboard screen matching the Giant Merchants Ant Design layout.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.embedded = false,
    this.onOpenCustomersTab,
    this.onOpenOrdersTab,
    this.onOpenProfileTab,
  });

  final bool embedded;
  final VoidCallback? onOpenCustomersTab;
  final ValueChanged<OrderFilterTab>? onOpenOrdersTab;
  final VoidCallback? onOpenProfileTab;

  Future<void> _selectDateRange(
    BuildContext context,
    SalesDataService service,
  ) async {
    final now = service.now;
    final picked = await AntDateRangeDialog.show(
      context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
      initialRange: service.selectedRange,
      today: now,
    );
    if (picked != null) {
      service.updateDateRange(picked);
    }
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final metrics = service.metrics;
    final currentMonthRange = service.monthRangeForOffset(0);
    final currentMonthIncentive =
        service.currentEmployeeIncentiveInRange(currentMonthRange);

    final content = SafeArea(
      top: !embedded,
      bottom: !embedded,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GreetingHeroCard(
              employee: service.currentEmployee,
              currentDate: service.now,
              onAvatarTap: onOpenProfileTab ??
                  () => _push(context, const ProfileScreen()),
            ),
            const SizedBox(height: AppSpacing.md),
            QuickActionsCard(
              onNewOrderTap: () => _push(context, const NewOrderScreen()),
              onAddCustomerTap: () =>
                  _push(context, const AddCustomerScreen()),
              onCustomersTap: onOpenCustomersTab ??
                  () => _push(context, const CustomersScreen()),
              onMyOrdersTap: () {
                if (onOpenOrdersTab != null) {
                  onOpenOrdersTab!(OrderFilterTab.all);
                } else {
                  _push(context, const MyOrdersScreen());
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DashboardIncentiveCard(
              monthLabel: AppFormatters.formatShortMonth(service.now),
              earnedAmount: currentMonthIncentive.earnedAmount,
              onIncentiveTap: () => _push(context, const MyIncentivesScreen()),
              onRankingTap: () =>
                  _push(context, const IncentiveRankingScreen()),
            ),
            const SizedBox(height: AppSpacing.lg),
            TodaySummarySection(
              isToday: service.isSelectedRangeToday,
              selectedRange: service.selectedRange,
              metrics: metrics,
              onDateRangeTap: () => _selectDateRange(context, service),
              onOrdersPlacedTap: () {
                if (onOpenOrdersTab != null) {
                  onOpenOrdersTab!(OrderFilterTab.sent);
                } else {
                  _push(
                    context,
                    const MyOrdersScreen(initialTab: OrderFilterTab.sent),
                  );
                }
              },
              onCollectedTap: () =>
                  _push(context, const CollectedPaymentsScreen()),
              onDraftOrdersTap: () {
                if (onOpenOrdersTab != null) {
                  onOpenOrdersTab!(OrderFilterTab.draft);
                } else {
                  _push(
                    context,
                    const MyOrdersScreen(initialTab: OrderFilterTab.draft),
                  );
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            DayByDaySection(
              summaries: metrics.dailySummaries,
              showResetDateAction: !service.isSelectedRangeToday,
              onResetToToday: service.resetDateRangeToToday,
            ),
          ],
        ),
      ),
    );

    if (embedded) return content;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        showLogo: true,
        showMenuButton: true,
        notificationCount: service.unreadNotificationsCount,
        onLogoTap: () => _push(context, const ProfileScreen()),
        onNotificationTap: () => _push(context, const NotificationsScreen()),
      ),
        drawer: GiantMerchantsDrawer(
        employee: service.currentEmployee,
        selectedTabIndex: 0,
        onSelectTab: (index) {
          switch (index) {
            case 0:
              Navigator.of(context).popUntil((route) => route.isFirst);
            case 1:
              _push(context, const CustomersScreen());
            case 2:
              _push(context, const MyOrdersScreen());
            case 3:
              _push(context, const ProfileScreen());
          }
        },
        onNewOrderTap: () => _push(context, const NewOrderScreen()),
        onSignOutTap: service.signOut,
      ),
      body: content,
    );
  }
}
