import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/app_feedback.dart';
import '../../services/sales_data_service.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/giant_merchants_drawer.dart';
import '../customers/customers_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../notifications/notifications_screen.dart';
import '../orders/my_orders_screen.dart';
import '../orders/new_order_screen.dart';
import '../profile/profile_screen.dart';

/// Root Home Dashboard shell with persistent hamburger drawer and clean
/// push/pop navigation + Android system back handling so back always navigates
/// cleanly inside the app rather than exiting unexpectedly.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  final int initialTabIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  DateTime? _lastBackPressedAt;

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  void _handleRootBack(BuildContext context) {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
      return;
    }
    final now = DateTime.now();
    if (_lastBackPressedAt == null ||
        now.difference(_lastBackPressedAt!) > const Duration(seconds: 2)) {
      _lastBackPressedAt = now;
      AppFeedback.showMessage(
        context,
        'Press back again to exit Giant Merchants.',
      );
      return;
    }
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final notificationBadge = service.settings.enableOrderAlerts
        ? service.unreadNotificationsCount
        : 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleRootBack(context);
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.colorBgLayout,
        appBar: GiantMerchantsAppBar(
          title: AppStrings.appTitle,
          showLogo: true,
          showMenuButton: true,
          notificationCount: notificationBadge,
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
        body: DashboardScreen(
          embedded: true,
          onOpenCustomersTab: () => _push(context, const CustomersScreen()),
          onOpenOrdersTab: (filter) => _push(
            context,
            MyOrdersScreen(initialTab: filter),
          ),
          onOpenProfileTab: () => _push(context, const ProfileScreen()),
        ),
      ),
    );
  }
}
