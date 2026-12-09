import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/app_feedback.dart';
import '../../services/sales_data_service.dart';
import '../../shared/widgets/app_bar_add_button.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/giant_merchants_bottom_nav.dart';
import '../customers/add_customer_screen.dart';
import '../customers/customers_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../notifications/notifications_screen.dart';
import '../orders/my_orders_screen.dart';
import '../orders/new_order_screen.dart';
import '../profile/profile_screen.dart';

/// Root Home shell with persistent 5-slot footer navigation (Home, Customers,
/// + Sales Order, Orders, Profile) and Android system back handling.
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
  late int _selectedIndex;
  OrderFilterTab _ordersInitialTab = OrderFilterTab.all;
  DateTime? _lastBackPressedAt;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex.clamp(0, 3);
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  void _selectTab(int index, {OrderFilterTab? ordersFilter}) {
    setState(() {
      _selectedIndex = index;
      if (ordersFilter != null) {
        _ordersInitialTab = ordersFilter;
      }
    });
  }

  void _handleRootBack(BuildContext context) {
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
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

  String get _currentTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Customers';
      case 2:
        return 'My Orders';
      case 3:
        return 'Sales Profile';
      default:
        return AppStrings.appTitle;
    }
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
        backgroundColor: AppColors.colorBgLayout,
        appBar: GiantMerchantsAppBar(
          title: _currentTitle,
          showLogo: _selectedIndex == 0,
          showMenuButton: false,
          notificationCount: notificationBadge,
          onLogoTap: () => _selectTab(3),
          onNotificationTap: () => _push(
            context,
            NotificationsScreen(
              onSelectShellTab: (index) => _selectTab(
                index,
                ordersFilter: index == 2 ? OrderFilterTab.all : null,
              ),
            ),
          ),
          actions: _selectedIndex == 1
              ? [
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: AppBarAddButton(
                      key: const Key('customers_appbar_add_btn'),
                      onPressed: () =>
                          _push(context, const AddCustomerScreen()),
                    ),
                  ),
                ]
              : null,
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            DashboardScreen(
              embedded: true,
              onOpenCustomersTab: () => _selectTab(1),
              onOpenOrdersTab: (filter) =>
                  _selectTab(2, ordersFilter: filter),
              onOpenProfileTab: () => _selectTab(3),
            ),
            const CustomersScreen(embedded: true),
            MyOrdersScreen(
              embedded: true,
              initialTab: _ordersInitialTab,
            ),
            const ProfileScreen(embedded: true),
          ],
        ),
        bottomNavigationBar: GiantMerchantsBottomNav(
          selectedIndex: _selectedIndex,
          onSelectTab: (index) => _selectTab(
            index,
            ordersFilter: index == 2 ? OrderFilterTab.all : null,
          ),
          onNewOrderTap: () => _push(context, const NewOrderScreen()),
        ),
      ),
    );
  }
}
