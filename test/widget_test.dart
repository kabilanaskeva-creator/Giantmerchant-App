import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_employee_app/core/theme/app_theme.dart';
import 'package:sales_employee_app/core/utils/payment_proof_picker.dart';
import 'package:sales_employee_app/features/customers/widgets/customer_location_sheet.dart';
import 'package:sales_employee_app/features/orders/take_order_screen.dart';
import 'package:sales_employee_app/features/orders/widgets/order_cart_sheet.dart';
import 'package:sales_employee_app/main.dart';
import 'package:sales_employee_app/models/customer_model.dart';
import 'package:sales_employee_app/models/order_model.dart';
import 'package:sales_employee_app/services/sales_data_service.dart';
import 'package:sales_employee_app/shared/components/ant_date_range_dialog.dart';
import 'package:sales_employee_app/shared/components/ant_date_range_picker.dart';

void main() {
  DateTime fixedAfternoon() => DateTime(2026, 11, 28, 15, 24);

  void useMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets(
      'Home dashboard has 5-slot footer navigation and default Tier 1-3 + Order Buffer limits active',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    expect(
      AppTheme.lightTheme.textTheme.bodyMedium?.fontFamily,
      AppTheme.defaultFontFamily,
    );
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    expect(service.settings.enableMaxOutstandingInvoice, true);
    expect(service.settings.maxOutstandingInvoice, 1);
    expect(service.settings.enableMaxOutstandingBalance, true);
    expect(service.settings.maxOutstandingBalance, 100.0);
    expect(
      service.settings.tierLowestPriceLimits[CustomerTier.tier1]?['prod-borbon'],
      180.0,
    );
    expect(
      service.settings.tierLowestPriceLimits[CustomerTier.tier2]?['prod-borbon'],
      188.0,
    );
    expect(
      service.settings.tierLowestPriceLimits[CustomerTier.tier3]?['prod-borbon'],
      195.0,
    );

    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // App bar title, notification badge count, and exact logo image widget
    expect(find.text('Giant Merchants'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsNothing);
    expect(find.text('1'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    // Greeting hero card
    expect(find.text('Good afternoon,'), findsOneWidget);
    expect(find.text('Basha'), findsOneWidget);
    expect(find.text('Saturday, 28 November 2026'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);

    // Quick actions
    expect(find.text('Take Order'), findsOneWidget);
    expect(find.text('Add Customer'), findsOneWidget);
    expect(find.text('Customers'), findsWidgets);
    expect(find.text('My Orders'), findsOneWidget);

    // 5-slot footer navigation appears with Home, Customers, Sales Order, Orders, Profile
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Sales Order'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Dashboard Incentive & Ranking summary strip + Today KPI section
    expect(find.text('Incentive · Nov'), findsOneWidget);
    expect(find.text('Ranking'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('28/11/26'), findsNWidgets(2));
    expect(find.text('₹0.00'), findsNWidgets(3));
    expect(find.text('0 orders placed'), findsOneWidget);
    expect(find.text('Collected (0)'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Draft orders'), findsOneWidget);

    // Day by day empty state
    expect(find.text('Day by day'), findsOneWidget);
    expect(find.text('No orders or payments on this date'), findsOneWidget);

    // Attendance must not appear anywhere
    expect(find.textContaining('Attendance'), findsNothing);

    // Tap Profile in footer -> verify Profile & default Order Buffer settings
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('App Settings & Preferences'));
    await tester.tap(find.text('App Settings & Preferences'));
    await tester.pumpAndSettle();

    expect(find.text('Order Buffer'), findsOneWidget);
    expect(find.text('Applies to all 8 customer(s)'), findsOneWidget);
    expect(find.text('Max outstanding invoice'), findsOneWidget);
    expect(find.text('Max outstanding balance'), findsOneWidget);
    expect(find.text('Product Pricing'), findsOneWidget);
  });

  testWidgets(
      'New Sales Order searchable dropdown shows Tier 1-3 tags and expands inline catalog',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Tap New Order -> opens New Sales Order screen
    await tester.tap(find.text('New Order'));
    await tester.pumpAndSettle();

    expect(find.text('New Sales Order'), findsOneWidget);
    expect(find.text('Beat'), findsOneWidget);
    expect(find.text('TARAMANI -1 (1)'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Select customer in TARAMANI -1'), findsOneWidget);
    expect(find.text('+ Add new customer'), findsOneWidget);
    expect(find.text('Shop by category'), findsOneWidget);
    expect(find.byKey(const Key('shop_category_cookies')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Rice & Grains')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Oils & Ghee')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Spices & Masala')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Beverages')), findsOneWidget);
    expect(find.byKey(const Key('take_order_btn')), findsNothing);

    // Toggle category Search icon -> shows category search bar and filters live
    expect(find.byKey(const Key('category_search_input')), findsNothing);
    await tester.tap(find.byKey(const Key('category_search_toggle_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category_search_input')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('category_search_input')),
      'rice',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop_category_Rice & Grains')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_cookies')), findsNothing);
    await tester.tap(find.byKey(const Key('category_search_toggle_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop_category_cookies')), findsOneWidget);

    // Switch Beat to VELACHERY -1 (3) to verify Tier 1, Tier 2, Tier 3 tags
    await tester.tap(find.text('TARAMANI -1 (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('VELACHERY -1 (3)').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select customer in VELACHERY -1'));
    await tester.pumpAndSettle();
    expect(find.text('Assigned to me'), findsOneWidget);
    expect(find.text('Tier 1'), findsOneWidget);
    expect(find.text('Tier 2'), findsOneWidget);
    expect(find.text('Tier 3'), findsOneWidget);

    // Switch back to TARAMANI -1 (1) and select Sri Murugan Stores (Tier 1)
    await tester.tap(find.text('VELACHERY -1 (3)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TARAMANI -1 (1)').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select customer in TARAMANI -1'));
    await tester.pumpAndSettle();
    expect(find.text('Sri Murugan Stores (TARAMANI -1)'), findsOneWidget);
    await tester.tap(find.text('Sri Murugan Stores (TARAMANI -1)'));
    await tester.pumpAndSettle();

    // Selecting customer shows Tier notice and Order limit exceeded banner, Take Order still waits for category
    expect(
      find.text('Tier 1 customer – Tier 1 lowest prices apply'),
      findsOneWidget,
    );
    expect(find.text('Order limit exceeded'), findsOneWidget);
    expect(find.byKey(const Key('take_order_btn')), findsNothing);

    // Select cookies category -> Take Order button appears
    await tester.ensureVisible(find.byKey(const Key('shop_category_cookies')));
    await tester.tap(find.byKey(const Key('shop_category_cookies')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('take_order_btn')), findsOneWidget);

    // Tap Take Order -> navigates to split-pane TakeOrderScreen
    await tester.ensureVisible(find.byKey(const Key('take_order_btn')));
    await tester.tap(find.byKey(const Key('take_order_btn')));
    await tester.pumpAndSettle();

    // Header shows Category + Change category without customer name; Left rail shows All + subcategory Cream Cookies
    expect(find.text('Sri Murugan Stores · TARAMANI -1'), findsNothing);
    expect(find.text('cookies'), findsOneWidget);
    expect(find.byKey(const Key('change_category_btn')), findsOneWidget);
    await tester.tap(find.byKey(const Key('change_category_btn')));
    await tester.pumpAndSettle();
    expect(find.text('All Categories'), findsOneWidget);
    await tester.tap(find.byKey(const Key('shop_category_cookies')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('category_rail_all')), findsOneWidget);
    expect(
      find.byKey(const Key('category_rail_Cream Cookies')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('category_rail_Choco & Butter')),
      findsOneWidget,
    );
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Cream Cookies'), findsOneWidget);
    expect(find.text('Choco & Butter'), findsOneWidget);
    expect(find.text('5 items'), findsNWidgets(2));
    expect(find.text('borbon'), findsOneWidget);
    expect(find.text('SKU: 123 · MRP ₹20.00'), findsOneWidget);
    expect(find.text('Tier 1 · ₹180.00'), findsOneWidget);
    expect(find.text('₹198.00'), findsOneWidget);
    expect(find.text('₹200.00'), findsOneWidget);
    expect(find.text('Stock: 200 box'), findsOneWidget);
    expect(find.text('Mark Order'), findsOneWidget);

    // Tap Cream Cookies subcategory on the left rail -> filters items, and test collapse/expand arrow
    await tester.tap(find.byKey(const Key('category_rail_Cream Cookies')));
    await tester.pumpAndSettle();
    expect(find.text('borbon'), findsOneWidget);

    await tester.tap(find.byKey(const Key('category_rail_toggle_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Categories'), findsOneWidget);
    await tester.tap(find.byKey(const Key('category_rail_toggle_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category_rail_all')), findsOneWidget);

    // Increment borbon quantity to 4 -> ₹831.60 (4 * 198 = 792 + incl. GST ₹39.60)
    for (int i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pumpAndSettle();
    }

    expect(find.text('1 added'), findsOneWidget);
    expect(find.text('1 items · Qty 4'), findsOneWidget);
    expect(find.text('₹831.60'), findsOneWidget);
    expect(find.text('incl. GST ₹39.60'), findsOneWidget);

    // Tap Mark Order -> navigates to My Orders with Send for Approval (strict default limits)
    await tester.tap(find.text('Mark Order'));
    await tester.pumpAndSettle();

    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('Current order'), findsOneWidget);
    expect(find.text('In stock'), findsOneWidget);
    expect(find.text('Add Item'), findsOneWidget);
    expect(find.byKey(const Key('send_for_approval_btn')), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Sent'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Out for\ndelivery'), findsOneWidget);
    expect(find.text('Invoice'), findsOneWidget);

    // Send for Approval (2s) -> unlocks Save as Draft and Place Order
    await tester.tap(find.byKey(const Key('send_for_approval_btn')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Save as Draft'), findsOneWidget);
    expect(find.text('Place Order'), findsOneWidget);

    // Tap Place Order -> opens "Place this order?" dialog -> confirm -> Order Details screen
    await tester.tap(find.text('Place Order'));
    await tester.pumpAndSettle();
    expect(find.text('Place this order?'), findsOneWidget);
    expect(
      find.textContaining('The order goes to the office'),
      findsOneWidget,
    );

    await tester.tap(find.text('Place Order').last);
    await tester.pump(const Duration(milliseconds: 300));

    // Push notification banner + in-app notification + auto-created invoice
    expect(find.text('Order Placed Successfully'), findsOneWidget);
    expect(service.unreadNotificationsCount, 2);
    expect(service.invoices.any((i) => i.orderNumber == 'ORD-00002'), true);

    await tester.pumpAndSettle();

    // Arrives on OrderDetailsScreen (ORD-00002) with Sales order & Summary tabs
    expect(find.text('ORD-00002'), findsOneWidget);
    expect(find.text('GIANT MERCHANTS'), findsWidgets);
    expect(find.text('Sales order'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Sub Total'), findsOneWidget);
    expect(find.text('Round Off'), findsOneWidget);

    // Clicking top-left < (or Android back) from OrderDetailsScreen opens CustomerDetailsScreen directly on Invoice tab
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Sri Murugan Stores'), findsWidgets);
    expect(find.text('Create Sales Order'), findsOneWidget);
    expect(find.text('Ordered'), findsOneWidget);
    expect(find.text('Invoice'), findsOneWidget);
    expect(find.text('INVOICES'), findsOneWidget);
    expect(find.text('INV-00002'), findsOneWidget);
    expect(find.text('Record Payment'), findsOneWidget);

    // Return back through My Orders -> check Invoice tab -> back to Dashboard
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Current order'), findsNothing);
    expect(
      find.text(
        'Start a new order from the + button – it shows up here for review before sending.',
      ),
      findsOneWidget,
    );

    // Open My Orders -> Invoice tab shows auto-created INV-00002 with Record Payment
    await tester.tap(find.text('Invoice'));
    await tester.pumpAndSettle();
    expect(find.text('INV-00002'), findsOneWidget);
    expect(find.text('Record Payment'), findsWidgets);

    // System back from MyOrders goes to NewOrderScreen -> back again goes to Dashboard
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Good afternoon,'), findsOneWidget);

    // Clicking the Order Placed notification navigates directly to that order page
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Order Placed Successfully'), findsOneWidget);
    expect(find.text('View order ›'), findsOneWidget);
    await tester.tap(find.text('Order Placed Successfully'));
    await tester.pumpAndSettle();
    expect(find.text('ORD-00002'), findsOneWidget);
    expect(service.unreadNotificationsCount, 1);

    // Return back via Customer Invoice tab & Notifications to Dashboard
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('INVOICES'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Good afternoon,'), findsOneWidget);

    // Android back once on Dashboard prompts before exit
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Press back again to exit Giant Merchants.'), findsOneWidget);

    expect(find.text('₹831.60'), findsWidgets);
    expect(find.text('1 order placed'), findsOneWidget);
    expect(find.text('No orders or payments on this date'), findsNothing);
  });

  testWidgets('Adding Tier 2 customer updates Beat count and selects Tier 2 pricing',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Open New Sales Order and tap + Add new customer
    await tester.tap(find.text('New Order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add new customer'));
    await tester.pumpAndSettle();

    expect(find.text('New Customer'), findsOneWidget);
    expect(find.text('Customer Tier'), findsOneWidget);
    expect(find.text('Customer Type'), findsOneWidget);
    expect(find.text('Primary Contact'), findsOneWidget);
    expect(find.text('Display Name'), findsOneWidget);
    expect(find.text('Customer Number'), findsOneWidget);
    expect(find.text('Beat'), findsOneWidget);
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('+91'), findsNWidgets(2));
    expect(find.text('Other Details'), findsOneWidget);
    expect(find.text('GST Treatment'), findsOneWidget);
    expect(find.text('Unregistered Business'), findsOneWidget);
    expect(find.text('Address'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('add_customer_shop_input')),
      'Kaveri Provision Store',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('add_customer_mobile_input')),
        matching: find.byType(TextField),
      ),
      '9876543210',
    );

    // Select Tier 2 in Customer Tier dropdown
    await tester.ensureVisible(find.text('Tier 1'));
    await tester.tap(find.text('Tier 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tier 2').last);
    await tester.pumpAndSettle();

    // Switch to Address tab -> verify Billing & Shipping Address + Map Location -> fill Address & Pin code
    await tester.ensureVisible(find.text('Address').first);
    await tester.tap(find.text('Address').first);
    await tester.pumpAndSettle();
    expect(find.text('Billing Address'), findsOneWidget);
    expect(find.text('Shipping Address'), findsOneWidget);
    expect(find.text('Same as billing address'), findsOneWidget);
    expect(find.text('Map Location'), findsNWidgets(2));

    await tester.enterText(
      find.byKey(const Key('add_customer_address_input')),
      '12 Taramani Main Road',
    );
    await tester.enterText(
      find.byKey(const Key('add_customer_pincode_input')),
      '600113',
    );

    // Switch to Contact Persons tab -> verify inline row + Add Contact Person button
    await tester.ensureVisible(find.text('Contact Persons'));
    await tester.tap(find.text('Contact Persons'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add_contact_person_btn')), findsOneWidget);

    // Switch to Remarks tab -> verify Remarks (For Internal Use) + 0 / 1000 counter
    await tester.ensureVisible(find.text('Remarks'));
    await tester.tap(find.text('Remarks'));
    await tester.pumpAndSettle();
    expect(find.text('Remarks (For Internal Use)'), findsOneWidget);
    expect(find.text('0 / 1000'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('save_customer_btn')));
    await tester.tap(find.byKey(const Key('save_customer_btn')));
    await tester.pumpAndSettle();

    // Returned to New Sales Order with TARAMANI -1 (2), Tier 2 selected, then tap Take Order
    expect(find.text('TARAMANI -1 (2)'), findsOneWidget);
    expect(find.text('Kaveri Provision Store (TARAMANI -1)'), findsOneWidget);
    expect(
      find.text('Tier 2 customer – Tier 2 wholesale prices apply'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('shop_category_cookies')));
    await tester.tap(find.byKey(const Key('shop_category_cookies')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('take_order_btn')));
    await tester.tap(find.byKey(const Key('take_order_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Tier 2 · ₹188.00'), findsOneWidget);
  });

  testWidgets(
      'App opens on Splash then Login page, navigates to Dashboard after sign in, and returns to Login on logout',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(clock: fixedAfternoon);
    await tester.pumpWidget(
      GiantMerchantsApp(
        service: service,
        splashDuration: const Duration(milliseconds: 400),
      ),
    );

    // Branded SplashScreen renders Giant Merchants logo, title, and subtitle
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Giant Merchants'), findsOneWidget);
    expect(find.text('Food Products'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // After splash finishes, transitions cleanly to LoginScreen
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Sales Representative Sign In'), findsOneWidget);
    expect(find.text('Enter Sales Dashboard'), findsOneWidget);

    // Sign in -> transitions to Home Dashboard
    await tester.ensureVisible(find.text('Enter Sales Dashboard'));
    await tester.tap(find.text('Enter Sales Dashboard'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Good afternoon,'), findsOneWidget);

    // Open Profile via Hero avatar 'B' and sign out -> returns to LoginScreen
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Switch / Sign Out Account'));
    await tester.tap(find.text('Switch / Sign Out Account'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Sales Representative Sign In'), findsOneWidget);
    expect(find.text('Enter Sales Dashboard'), findsOneWidget);

    // Sign back in -> returns to Home Dashboard
    await tester.ensureVisible(find.text('Enter Sales Dashboard'));
    await tester.tap(find.text('Enter Sales Dashboard'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Good afternoon,'), findsOneWidget);
  });

  testWidgets(
      'Navigating via footer tabs switches cleanly between Home, Customers, Orders, Profile, and center Sales Order',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Switch to Customers tab via footer and test Beat dropdown + All / Assigned to me
    await tester.tap(find.text('Customers').last);
    await tester.pumpAndSettle();
    expect(find.text('All beats (8)'), findsOneWidget);
    expect(find.text('All (8)'), findsOneWidget);
    expect(find.text('Assigned to me (4)'), findsOneWidget);
    expect(find.text('CUSTOMERS'), findsOneWidget);
    expect(find.text('Assigned'), findsNWidgets(4));

    // Open searchable Beat dropdown and filter by TARAMANI -1 (1)
    await tester.tap(find.byKey(const Key('customers_beat_dropdown_trigger')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customers_beat_dropdown_menu')), findsOneWidget);
    expect(find.text('TARAMANI -1 (1)'), findsOneWidget);
    expect(find.text('VELACHERY -1 (3)'), findsOneWidget);
    await tester.tap(find.text('TARAMANI -1 (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Sri Murugan Stores'), findsOneWidget);
    expect(find.text('Sri Lakshmi Super Market'), findsNothing);

    // Reset to All beats (8) and toggle Assigned to me (4)
    await tester.tap(find.byKey(const Key('customers_beat_dropdown_trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All beats (8)').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('customers_tab_assigned')));
    await tester.pumpAndSettle();
    expect(find.text('Sri Murugan Stores'), findsOneWidget);
    expect(find.text('Velachery Food Bazar'), findsNothing);

    // Search by phone / name
    await tester.enterText(
      find.byKey(const Key('customers_search_input')),
      'Lakshmi',
    );
    await tester.pumpAndSettle();
    expect(find.text('Sri Lakshmi Super Market'), findsOneWidget);
    expect(find.text('Sri Murugan Stores'), findsNothing);

    // Switch to Orders tab, Profile tab, center + Sales Order, and back to Home
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ORD-00001'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Employee ID'), findsOneWidget);

    await tester.tap(find.byKey(const Key('footer_sales_order_btn')));
    await tester.pumpAndSettle();
    expect(find.text('New Sales Order'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Good afternoon,'), findsOneWidget);
  });

  testWidgets(
      'Default Tier 1-3 lowest price limits trigger red alert tag and blur Mark Order without opening Settings',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Open New Sales Order directly -> select Tier 1 customer (default limit ₹180.00)
    await tester.tap(find.text('New Order'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select customer in TARAMANI -1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sri Murugan Stores (TARAMANI -1)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('shop_category_cookies')));
    await tester.tap(find.byKey(const Key('shop_category_cookies')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('take_order_btn')));
    await tester.tap(find.byKey(const Key('take_order_btn')));
    await tester.pumpAndSettle();

    // Add 1 borbon box and edit Rate below default Tier 1 limit (19 < 180)
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();

    final rateInput = find.byKey(const Key('rate_input_prod-borbon'));
    await tester.ensureVisible(rateInput);
    await tester.enterText(rateInput, '19');
    await tester.pumpAndSettle();

    // Displayed product price remains fixed at ₹198.00 (₹200.00 strikethrough) and does not change to ₹19.00
    expect(find.text('₹198.00'), findsOneWidget);
    expect(find.text('₹200.00'), findsOneWidget);
    expect(find.text('₹19.00'), findsNothing);

    // Expect red alert tag and blurred Mark Order button
    expect(find.text('Lowest Price Alert'), findsWidgets);
    expect(
      find.text('Edited amount is below Tier 1 limit (₹180.00)'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('mark_order_blurred')), findsOneWidget);

    // Raise Rate back to 180 -> red tag disappears and Mark Order unlocks
    await tester.enterText(rateInput, '180');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mark_order_blurred')), findsNothing);
    expect(find.text('Lowest Price Alert'), findsNothing);

    await tester.tap(find.text('Mark Order'));
    await tester.pumpAndSettle();
    expect(find.text('Current order'), findsOneWidget);
    await tester.tap(find.byKey(const Key('send_for_approval_btn')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Place Order'));
    await tester.pumpAndSettle();
    expect(find.text('Place this order?'), findsOneWidget);
    await tester.tap(find.text('Place Order').last);
    await tester.pumpAndSettle();
    expect(find.text('ORD-00002'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Sri Murugan Stores'), findsWidgets);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('1 order placed'), findsOneWidget);
  });

  testWidgets(
      'Customer Details Invoice tab supports Record Payment modal and invoice generation from Order Details',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Open Customers directory, verify per-card Location icon, and tap Sri Lakshmi Super Market (seeded INV-00001 ₹576, ₹476 due)
    await tester.tap(find.text('Customers').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customer_card_location_cust-2')), findsOneWidget);
    await tester.tap(find.text('Sri Lakshmi Super Market'));
    await tester.pumpAndSettle();

    expect(find.text('CUS-00002 · VELACHERY -1'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_outlined), findsWidgets);
    expect(find.byKey(const Key('customer_hero_location_btn')), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.byKey(const Key('edit_customer_btn')), findsOneWidget);

    // Tap Location button -> opens compact Navigate to Map popup -> close it
    await tester.tap(find.byKey(const Key('customer_hero_location_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('location_navigate_map_btn')), findsOneWidget);
    expect(find.byKey(const Key('location_cancel_btn')), findsOneWidget);
    expect(find.text('Navigate to Map'), findsOneWidget);
    expect(find.text('GPS Coordinates / Landmark Pin'), findsNothing);
    await tester.tap(find.byKey(const Key('location_cancel_btn')));
    await tester.pumpAndSettle();

    expect(find.text('₹476.00'), findsOneWidget);
    expect(find.text('Outstanding'), findsOneWidget);

    // Switch to Invoice tab -> verify row + Edit button -> tap INV-00001 row to open InvoiceDetailsScreen
    await tester.tap(find.text('Invoice').last);
    await tester.pumpAndSettle();
    expect(find.text('INVOICES'), findsOneWidget);
    expect(find.text('INV-00001'), findsOneWidget);
    expect(find.byKey(const Key('edit_invoice_INV-00001')), findsOneWidget);
    expect(find.text('Outstanding ₹476.00'), findsOneWidget);
    expect(find.text('Record Payment'), findsOneWidget);

    // Tapping invoice row opens Invoice Details page (< INV-00001, Tax invoice & Summary)
    await tester.tap(find.text('INV-00001'));
    await tester.pumpAndSettle();
    expect(find.text('INV-00001'), findsOneWidget);
    expect(find.text('Tax invoice'), findsOneWidget);
    expect(find.text('TAX INVOICE'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Balance Due'), findsOneWidget);
    expect(find.text('E-INVOICE QR (sample)'), findsOneWidget);

    // Switch to Summary tab on InvoiceDetailsScreen
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('SENT'), findsOneWidget);
    expect(find.text('Chocolate Cream Biscuit 100g'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('₹488.00'), findsOneWidget);

    // Tap red Record Payment button on InvoiceDetailsScreen -> record partial payment ₹200
    await tester.tap(find.byKey(const Key('invoice_detail_record_payment_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Record Payment for INV-00001'), findsOneWidget);
    expect(find.textContaining('Amount Received'), findsOneWidget);
    expect(find.textContaining('Payment Date'), findsOneWidget);
    expect(find.textContaining('Payment Mode'), findsOneWidget);
    expect(find.textContaining('Deposit To'), findsOneWidget);

    // Record partial payment of ₹200 -> remaining due drops to ₹276.00
    await tester.enterText(
      find.widgetWithText(TextFormField, '476.00'),
      '200',
    );
    await tester.ensureVisible(find.byKey(const Key('send_for_approve_btn')));
    await tester.tap(find.byKey(const Key('send_for_approve_btn')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('₹276.00'), findsOneWidget);

    // Return back to CustomerDetailsScreen and verify updated row balance
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('₹276.00'), findsOneWidget);
    expect(find.text('Outstanding ₹276.00'), findsOneWidget);

    // Return back to Customers tab -> switch to Home -> My Orders -> open ORD-00001 -> mark Invoiced
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('ORD-00001'));
    await tester.pumpAndSettle();

    expect(find.text('ORD-00001'), findsOneWidget);
    await tester.tap(find.text('Invoiced'));
    await tester.pumpAndSettle();
    expect(find.text('Generated'), findsOneWidget);
  });

  testWidgets(
      'Default Order Buffer limits show Order limit exceeded alert and 2-second Send for Approval unlocks Place Order',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Open New Sales Order directly (strict defaults: balance limit ₹100, invoice limit 1)
    await tester.tap(find.text('New Order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select customer in TARAMANI -1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sri Murugan Stores (TARAMANI -1)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('shop_category_cookies')));
    await tester.tap(find.byKey(const Key('shop_category_cookies')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('take_order_btn')));
    await tester.tap(find.byKey(const Key('take_order_btn')));
    await tester.pumpAndSettle();

    // Add 1 borbon box (₹207.90 + existing ₹147 = ₹354.90 > ₹100, 1 order >= 1)
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('take_order_limit_exceeded_banner')),
      findsOneWidget,
    );
    expect(
      find.textContaining('1 outstanding order – limit is 1'),
      findsOneWidget,
    );
    expect(
      find.textContaining('limit is ₹100.00'),
      findsOneWidget,
    );

    await tester.tap(find.text('Mark Order'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('current_order_limit_alert')), findsOneWidget);
    expect(find.byKey(const Key('send_for_approval_btn')), findsOneWidget);
    expect(find.text('Place Order'), findsNothing);

    // Tap Send for Approval -> 2-second Timer -> unlocks Place Order -> Place Order dialog -> OrderDetails
    await tester.tap(find.byKey(const Key('send_for_approval_btn')));
    await tester.pump();
    expect(find.text('Sending for Approval...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('current_order_approved_banner')),
      findsOneWidget,
    );
    expect(find.text('Place Order'), findsOneWidget);

    await tester.tap(find.text('Place Order'));
    await tester.pumpAndSettle();
    expect(find.text('Place this order?'), findsOneWidget);
    await tester.tap(find.text('Place Order').last);
    await tester.pumpAndSettle();
    expect(find.text('ORD-00002'), findsOneWidget);

    // Return to Dashboard -> New Sales Order again -> 2 orders >= default invoice limit 1
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select customer in TARAMANI -1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sri Murugan Stores (TARAMANI -1)'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('2 outstanding orders – limit is 1'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Notifications screen displays overdue invoices hero card, filter, View invoice, and Collect payment flow',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(GiantMerchantsApp(service: service));
    await tester.pumpAndSettle();

    // Open Notifications via bell icon
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Overdue from your customers'), findsOneWidget);
    expect(find.text('₹476.00'), findsNWidgets(2));
    expect(find.text('1 invoice · 1 unread'), findsOneWidget);
    expect(find.text('OVERDUE PAYMENTS'), findsOneWidget);
    expect(find.text('All 1'), findsOneWidget);
    expect(find.text('Unread 1'), findsOneWidget);
    expect(find.text('Sri Lakshmi Super Market'), findsOneWidget);
    expect(find.text('INV-00001 · due 23/11/2026'), findsOneWidget);
    expect(find.text('Overdue by 5 days'), findsOneWidget);
    expect(find.text('Record payment'), findsOneWidget);
    expect(find.text('View invoice'), findsOneWidget);

    // Filter Unread 1 -> shows INV-00001
    await tester.tap(find.text('Unread 1'));
    await tester.pumpAndSettle();
    expect(find.text('Sri Lakshmi Super Market'), findsOneWidget);

    // View invoice navigates to InvoiceDetailsScreen and marks it read
    await tester.tap(find.text('View invoice'));
    await tester.pumpAndSettle();
    expect(find.text('INV-00001'), findsOneWidget);
    expect(find.text('Tax invoice'), findsOneWidget);

    // Return to Notifications -> now 0 unread, switch back to All 1 and Collect payment
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 invoice · 0 unread'), findsOneWidget);
    expect(find.text('Unread 0'), findsOneWidget);
    expect(find.text('No unread overdue invoices'), findsOneWidget);

    await tester.tap(find.text('All 1'));
    await tester.pumpAndSettle();
    expect(find.text('Record payment'), findsOneWidget); 
    await tester.tap(find.text('Record payment'));
    await tester.pumpAndSettle();
    expect(find.text('Record Payment for INV-00001'), findsOneWidget);
    expect(find.text('Balance due: ₹476.00'), findsOneWidget);
    expect(
      find.widgetWithText(TextFormField, '476.00'),
      findsOneWidget,
    );

    // Send for Approve (2s load -> records full payment -> overdue summary clears to 0)
    await tester.ensureVisible(find.byKey(const Key('send_for_approve_btn')));
    await tester.tap(find.byKey(const Key('send_for_approve_btn')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('₹0.00'), findsOneWidget);
    expect(find.text('0 invoices · 0 unread'), findsOneWidget);
    expect(find.text('No overdue invoices right now'), findsOneWidget);
  });

  testWidgets(
      'AddCustomerScreen safely handles dropdown changes, contact row add/remove, GST prefill dialog, and pop without dependency errors',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(GiantMerchantsApp(service: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Customer'));
    await tester.pumpAndSettle();

    // Open and close GST Portal Prefill dialog
    await tester.tap(find.text('Prefill ›'));
    await tester.pumpAndSettle();
    expect(
      find.text('Prefill Customer Details From the GST Portal'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('gst_prefill_fetch_btn')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();

    // Open Customer Number Preferences dialog via gear button
    await tester.ensureVisible(find.byKey(const Key('customer_number_settings_btn')));
    await tester.tap(find.byKey(const Key('customer_number_settings_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Configure Customer Number Preferences'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('customer_number_prefix_input')),
      'GM-',
    );
    await tester.pumpAndSettle();
    expect(find.text('Next number: GM-00009'), findsOneWidget);
    await tester.tap(find.byKey(const Key('save_customer_number_pref_btn')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'GM-00009'), findsOneWidget);

    // Searchable GST Treatment dropdown + Add GST Treatment popup
    await tester.ensureVisible(find.byKey(const Key('gst_treatment_dropdown_trigger')));
    await tester.tap(find.byKey(const Key('gst_treatment_dropdown_trigger')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gst_treatment_search_input')), findsOneWidget);
    expect(
      find.text('Business that is registered under GST'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('add_gst_treatment_trigger')));
    await tester.tap(find.byKey(const Key('add_gst_treatment_trigger')));
    await tester.pumpAndSettle();
    expect(find.text('Add GST Treatment'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('new_gst_treatment_input')),
      'Special Economic Zone',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_add_gst_treatment_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Special Economic Zone'), findsOneWidget);

    // Select Registered Business - Regular via searchable dropdown
    await tester.ensureVisible(
      find.byKey(const Key('gst_treatment_dropdown_trigger')),
    );
    await tester.tap(find.byKey(const Key('gst_treatment_dropdown_trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Registered Business - Regular').last);
    await tester.pumpAndSettle();
    expect(find.text('Registered Business - Regular'), findsOneWidget);
    expect(find.byKey(const Key('add_customer_gstin_input')), findsOneWidget);

    // Switch to Contact Persons tab, add a contact row, then delete the first one
    await tester.ensureVisible(find.text('Contact Persons'));
    await tester.tap(find.text('Contact Persons'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('add_contact_person_btn')));
    await tester.tap(find.byKey(const Key('add_contact_person_btn')));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();

    // Pop screen cleanly with no assertion/disposal errors
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Good afternoon,'), findsOneWidget);
  });

  testWidgets(
      'CustomerCard displays Orders/Due summary and Collect + New Order pill buttons',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(GiantMerchantsApp(service: service));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Customers').first);
    await tester.pumpAndSettle();

    expect(find.text('Orders: 1'), findsOneWidget);
    expect(find.text('Due: ₹476.00'), findsOneWidget);
    expect(find.byKey(const Key('customer_card_collect_cust-2')), findsOneWidget);
    expect(
      find.byKey(const Key('customer_card_new_order_cust-1')),
      findsOneWidget,
    );

    // Tapping Collect on Sri Lakshmi Super Market opens Record Payment for INV-00001
    await tester.tap(find.byKey(const Key('customer_card_collect_cust-2')));
    await tester.pumpAndSettle();
    expect(find.text('Record Payment for INV-00001'), findsOneWidget);
    await tester.ensureVisible(find.text('Cancel').last);
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();

    // Tapping New Order on Sri Murugan Stores opens NewOrderScreen showing only categories first
    await tester.ensureVisible(
      find.byKey(const Key('customer_card_new_order_cust-1')),
    );
    await tester.tap(find.byKey(const Key('customer_card_new_order_cust-1')));
    await tester.pumpAndSettle();
    expect(find.text('New Sales Order'), findsOneWidget);
    expect(find.text('Beat'), findsNothing);
    expect(find.text('Shop by category'), findsOneWidget);
    expect(find.byKey(const Key('shop_category_cookies')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Rice & Grains')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Oils & Ghee')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Spices & Masala')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_Beverages')), findsOneWidget);
    expect(find.byKey(const Key('take_order_btn')), findsNothing);

    // Toggle category Search icon -> shows category search bar and filters live
    expect(find.byKey(const Key('category_search_input')), findsNothing);
    await tester.tap(find.byKey(const Key('category_search_toggle_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category_search_input')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('category_search_input')),
      'rice',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop_category_Rice & Grains')), findsOneWidget);
    expect(find.byKey(const Key('shop_category_cookies')), findsNothing);
    await tester.tap(find.byKey(const Key('category_search_toggle_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('shop_category_cookies')), findsOneWidget);

    await tester.tap(find.byKey(const Key('shop_category_cookies')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('take_order_btn')), findsOneWidget);
    await tester.tap(find.byKey(const Key('take_order_btn')));
    await tester.pumpAndSettle();
    expect(find.text('cookies'), findsOneWidget);
    expect(find.text('Change category'), findsOneWidget);
  });

  testWidgets(
      'E-invoiced orders credit salesperson incentives in Dashboard, My Incentives, and Incentive Ranking',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(GiantMerchantsApp(service: service));
    await tester.pumpAndSettle();

    // Initially ORD-00001 is outForDelivery, so Basha has ₹0.00 earned
    expect(find.text('Incentive · Nov'), findsOneWidget);

    // Converting ORD-00001 (2 box borbon @ ₹100.00/box) to Invoice earns ₹200.00
    service.updateOrderStatus('ord-seed-1', OrderStatus.invoice);
    await tester.pumpAndSettle();
    expect(find.text('₹200.00'), findsOneWidget);

    // Open My Incentives from Dashboard strip
    await tester.tap(find.byKey(const Key('dashboard_incentive_card')));
    await tester.pumpAndSettle();
    expect(find.text('My Incentives'), findsOneWidget);
    expect(find.text('Incentive earned'), findsOneWidget);
    expect(find.text('1 order(s) · 2 unit(s)'), findsOneWidget);
    expect(find.text('By product'), findsOneWidget);
    expect(find.text('borbon'), findsNWidgets(2));
    expect(find.text('2 box'), findsOneWidget);
    expect(find.text('₹200.00'), findsNWidgets(2));
    expect(find.text('Incentive per unit (50 of 50 products)'), findsOneWidget);
    expect(find.text('₹100.00 / box'), findsOneWidget);

    // Navigate to Incentive Ranking via banner
    await tester.tap(find.byKey(const Key('my_incentives_ranking_banner')));
    await tester.pumpAndSettle();
    expect(find.text('Incentive Ranking'), findsOneWidget);
    expect(find.text('Week wise'), findsOneWidget);
    expect(find.text('Month wise'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('23 Nov – 29 Nov 2026'), findsOneWidget);
    expect(find.text('Total incentives'), findsOneWidget);
    // ORD-00001 was created on 2 Nov (This month, not 23–29 Nov This week), so This week total is ₹2,600.00
    expect(find.text('₹2,600.00'), findsWidgets);
    expect(find.text('Your rank'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
    expect(find.text('Siva'), findsNWidgets(2));
    expect(find.text('Basha (you)'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);

    // Navigate to Last week -> empty state
    await tester.tap(find.byKey(const Key('ranking_period_prev_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Last week'), findsOneWidget);
    expect(find.text('No incentives earned last week'), findsOneWidget);

    // Switch to Month wise -> shows This month (November 2026)
    await tester.tap(find.byKey(const Key('ranking_month_wise_tab')));
    await tester.pumpAndSettle();
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('₹2,800.00'), findsOneWidget);
  });

  testWidgets(
      'Customers AppBar shows + Add button, RecordPaymentSheet uses unified payment form, and Edit Customer locks Customer Tier',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(GiantMerchantsApp(service: service));
    await tester.pumpAndSettle();

    // Go to Customers tab
    await tester.tap(find.text('Customers').first);
    await tester.pumpAndSettle();

    // 1. AppBar shows "+ Add" button instead of person_add icon
    expect(find.byKey(const Key('customers_appbar_add_btn')), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.byIcon(Icons.person_add_alt_1_outlined), findsNothing);

    // Tapping "+ Add" opens Add Customer with editable Customer Tier
    await tester.tap(find.byKey(const Key('customers_appbar_add_btn')));
    await tester.pumpAndSettle();
    expect(find.text('New Customer'), findsOneWidget);
    await tester.tap(find.byKey(const Key('customer_tier_dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('Tier 2').last, findsOneWidget);
    await tester.tap(find.text('Tier 2').last);
    await tester.pumpAndSettle();

    // Pop back to Customers tab
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // 2. Tapping Record payment on cust-1 (Due: ₹0.00) opens RecordPaymentSheet
    // with the unified Image 4 form fields
    await tester.tap(find.byKey(const Key('customer_card_collect_cust-1')));
    await tester.pumpAndSettle();
    expect(find.text('Record Payment Collection'), findsOneWidget);
    expect(find.textContaining('Balance due:'), findsOneWidget);
    expect(find.textContaining('Amount Received'), findsOneWidget);
    expect(find.textContaining('Payment Date'), findsOneWidget);
    expect(find.textContaining('Payment Mode'), findsOneWidget);
    expect(find.textContaining('Deposit To'), findsOneWidget);
    expect(find.text('Cash Denomination'), findsOneWidget);
    expect(find.text('Payment proof'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Send for Approve'), findsOneWidget);

    // Enter amount and send for approve (2s load -> records payment)
    await tester.enterText(
      find.byKey(const Key('record_payment_amount_field')),
      '500',
    );
    await tester.ensureVisible(find.byKey(const Key('send_for_approve_btn')));
    await tester.tap(find.byKey(const Key('send_for_approve_btn')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(service.payments.first.amount, 500.0);

    // 3. Open cust-2 (Tier 2) -> Edit Customer -> Customer Tier is non-editable
    await tester.tap(find.text('Sri Lakshmi Super Market').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit_customer_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Edit Customer'), findsOneWidget);
    expect(
      find.text('Customer tier cannot be edited for existing customers.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

    // Tapping the locked Customer Tier field does not open dropdown menu
    await tester.tap(find.byKey(const Key('customer_tier_dropdown')));
    await tester.pumpAndSettle();
    expect(find.text('Lowest wholesale pricing'), findsOneWidget);
    expect(find.text('Standard wholesale pricing'), findsNothing);
    expect(find.text('Retail / regular pricing'), findsNothing);
  });

  testWidgets(
      'Category strip scrolls horizontally in 3 columns, InvoiceDetails supports editing recorded payments, and location popup resolves Google Maps links',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    // 1. Verify Google Maps URL resolution for pasted links, coords, and fallback
    final linkCustomer = CustomerModel(
      id: 'c-link',
      customerCode: 'CUS-999',
      shopName: 'Link Mart',
      contactName: 'Owner',
      phone: '+91 9999999999',
      beat: 'TARAMANI -1',
      address: 'Taramani',
      city: 'Chennai',
      tier: CustomerTier.tier1,
      locationPin: 'https://maps.app.goo.gl/abc123',
      createdAt: fixedAfternoon(),
    );
    expect(
      CustomerLocationSheet.resolveGoogleMapsUri(linkCustomer).toString(),
      'https://maps.app.goo.gl/abc123',
    );

    final coordCustomer = CustomerModel(
      id: 'c-coord',
      customerCode: 'CUS-998',
      shopName: 'Coord Mart',
      contactName: 'Owner',
      phone: '+91 9999999998',
      beat: 'TARAMANI -1',
      address: 'Taramani',
      city: 'Chennai',
      tier: CustomerTier.tier1,
      locationPin: '13.0827, 80.2707',
      createdAt: fixedAfternoon(),
    );
    expect(
      CustomerLocationSheet.resolveGoogleMapsUri(coordCustomer).toString(),
      contains('www.google.com/maps/search/'),
    );

    await tester.pumpWidget(GiantMerchantsApp(service: service));
    await tester.pumpAndSettle();

    // 2. Category strip uses horizontal scroll with 3 visible columns
    await tester.tap(find.text('Sales Order').last);
    await tester.pumpAndSettle();
    final scrollFinder = find.byKey(const Key('category_horizontal_scroll'));
    expect(scrollFinder, findsOneWidget);
    final scrollView = tester.widget<SingleChildScrollView>(scrollFinder);
    expect(scrollView.scrollDirection, Axis.horizontal);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // 3. Location icon on CustomerCard is shown for assigned/created customers
    // (cust-1) and hidden for unassigned customers (cust-4)
    await tester.tap(find.text('Customers').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customer_card_location_cust-1')), findsOneWidget);
    expect(find.byKey(const Key('customer_card_location_cust-4')), findsNothing);
    await tester.tap(find.byKey(const Key('customer_card_location_cust-1')));
    await tester.pumpAndSettle();
    expect(find.text('Navigate to Map'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.byKey(const Key('location_cancel_btn')));
    await tester.pumpAndSettle();

    // Unassigned customer detail screen also hides Location button
    await tester.ensureVisible(find.text('Velachery Food Bazar'));
    await tester.tap(find.text('Velachery Food Bazar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customer_hero_location_btn')), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // 4. Open Sri Lakshmi Super Market -> Invoice INV-00001 -> Record ₹200 -> Edit to ₹300
    await tester.ensureVisible(find.text('Sri Lakshmi Super Market').first);
    await tester.tap(find.text('Sri Lakshmi Super Market').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invoice').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('INV-00001').first);
    await tester.pumpAndSettle();

    expect(find.text('₹476.00'), findsWidgets);
    await tester.tap(find.byKey(const Key('invoice_detail_record_payment_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('record_payment_amount_field')),
      '200',
    );
    await tester.ensureVisible(find.byKey(const Key('send_for_approve_btn')));
    await tester.tap(find.byKey(const Key('send_for_approve_btn')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Payments recorded card appears with ₹200.00 and Edit button
    expect(find.text('₹276.00'), findsWidgets);
    expect(find.text('Payments recorded'), findsOneWidget);
    expect(find.text('₹200.00'), findsOneWidget);

    final payment = service.paymentsForInvoice('inv-seed-1').first;
    await tester.ensureVisible(
      find.byKey(Key('edit_recorded_payment_${payment.id}')),
    );
    await tester.tap(find.byKey(Key('edit_recorded_payment_${payment.id}')));
    await tester.pumpAndSettle();

    // Edit Payment dialog opens -> change amount to 300 -> Save changes
    expect(find.text('Edit Payment ${payment.receiptNumber}'), findsOneWidget);
    expect(find.text('INVOICE#'), findsOneWidget);
    expect(find.text('CAN APPLY UP TO'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('edit_payment_amount_field')),
      '300',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('edit_payment_save_btn')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit_payment_save_btn')));
    await tester.pumpAndSettle();

    // Outstanding drops to ₹176.00 and Payments recorded updates to ₹300.00
    expect(find.text('₹176.00'), findsWidgets);
    expect(find.text('₹300.00'), findsOneWidget);
  });

  testWidgets('Dashboard opens compact date range dialog and applies range',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AntDateRangePicker));
    await tester.pumpAndSettle();

    expect(find.byType(AntDateRangeDialog), findsOneWidget);
    expect(find.text('Select Date Range'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Last 7d'), findsOneWidget);

    // Verify dialog card stays compact instead of filling the full 430x932 viewport.
    final dialogCardFinder = find
        .descendant(
          of: find.byType(AntDateRangeDialog),
          matching: find.byType(Material),
        )
        .first;
    final dialogSize = tester.getSize(dialogCardFinder);
    expect(dialogSize.width, lessThanOrEqualTo(320));
    expect(dialogSize.height, lessThan(450));

    // Pick a custom range (10 Nov -> 15 Nov) from the compact calendar grid.
    final dialogFinder = find.byType(AntDateRangeDialog);
    await tester.tap(find.descendant(of: dialogFinder, matching: find.text('10')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: dialogFinder, matching: find.text('15')));
    await tester.pumpAndSettle();
    expect(find.text('10/11/26 → 15/11/26'), findsOneWidget);

    await tester.tap(find.descendant(of: dialogFinder, matching: find.text('Apply')));
    await tester.pumpAndSettle();

    expect(find.byType(AntDateRangeDialog), findsNothing);
    expect(find.text('Selected period'), findsOneWidget);
    expect(find.text('10/11/26'), findsOneWidget);
    expect(find.text('15/11/26'), findsOneWidget);

    // Re-open and apply the Last 7d preset.
    await tester.tap(find.byType(AntDateRangePicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last 7d'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('22/11/26'), findsOneWidget);
    expect(find.text('28/11/26'), findsOneWidget);
  });

  testWidgets(
      'TakeOrderScreen cart icon opens OrderCartSheet with product types, items, total, and Take Order button',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    final customer = service.customers.first;

    await tester.pumpWidget(
      SalesScope(
        service: service,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: TakeOrderScreen(customer: customer),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Add 2 units of first product and 1 unit of second product
    final addButtons = find.byIcon(Icons.add_rounded);
    await tester.tap(addButtons.at(0));
    await tester.pumpAndSettle();
    await tester.tap(addButtons.at(0));
    await tester.pumpAndSettle();
    await tester.tap(addButtons.at(1));
    await tester.pumpAndSettle();

    // Tap AppBar cart icon
    await tester.tap(find.byKey(const Key('take_order_cart_btn')));
    await tester.pumpAndSettle();

    expect(find.byType(OrderCartSheet), findsOneWidget);
    expect(find.text('Order Cart'), findsOneWidget);
    expect(find.text('Product Types'), findsOneWidget);
    expect(find.text('Total Items'), findsOneWidget);
    expect(find.text('Order Total'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('3 units'), findsOneWidget);
    expect(find.byKey(const Key('cart_sheet_take_order_btn')), findsOneWidget);
    expect(find.text('Take Order'), findsOneWidget);

    // Tap Take Order inside cart sheet -> stages order and opens MyOrdersScreen
    await tester.tap(find.byKey(const Key('cart_sheet_take_order_btn')));
    await tester.pumpAndSettle();

    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('Current order'), findsOneWidget);
  });

  testWidgets(
      'RecordPaymentForm custom dropdown switches between Cash Denomination and Cheque fields',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Open INV-00001 Collect modal via Notifications
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record payment'));
    await tester.pumpAndSettle();

    // Default Cash mode renders Cash Denomination table with Money Notes & Coins
    expect(find.text('Cash Denomination'), findsOneWidget);
    expect(find.byKey(const Key('cash_tab_notes')), findsOneWidget);
    expect(find.byKey(const Key('cash_tab_coins')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('denom_note_200')), '2');
    await tester.pumpAndSettle();
    expect(find.text('Notes Total'), findsOneWidget);
    expect(find.text('₹400.00'), findsWidgets);

    await tester.tap(find.byKey(const Key('cash_tab_coins')));
    await tester.pumpAndSettle();
    expect(find.text('Coins Total'), findsOneWidget);

    // Open custom Payment Mode dropdown and verify all 5 modes
    await tester.ensureVisible(
      find.byKey(const Key('payment_mode_dropdown_trigger')),
    );
    await tester.tap(find.byKey(const Key('payment_mode_dropdown_trigger')));
    await tester.pumpAndSettle();
    expect(find.text('Bank Transfer'), findsOneWidget);
    expect(find.text('Cheque'), findsOneWidget);
    expect(find.text('UPI'), findsOneWidget);
    expect(find.text('NEFT/RTGS'), findsOneWidget);

    // Switch to Cheque -> swaps to Cheque Date, Cheque Number, Bank Name, Payment Received From
    await tester.tap(find.text('Cheque'));
    await tester.pumpAndSettle();
    expect(find.text('Cash Denomination'), findsNothing);
    expect(find.byKey(const Key('cheque_date_picker')), findsOneWidget);
    expect(find.byKey(const Key('cheque_number_input')), findsOneWidget);
    expect(find.byKey(const Key('cheque_bank_input')), findsOneWidget);
    expect(find.byKey(const Key('cheque_received_from_input')), findsOneWidget);
    expect(find.text('IDFC BANK - 10274826042'), findsOneWidget);

    // Entering Amount above Balance due (₹476.00 -> ₹600.00) shows one-line alert,
    // disables other payment fields, and highlights Send for Approve (2s load -> saves)
    await tester.enterText(
      find.byKey(const Key('record_payment_amount_field')),
      '600',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('payment_excess_inline_alert')), findsOneWidget);
    expect(find.byKey(const Key('send_for_approve_btn')), findsOneWidget);
    expect(find.text('Save'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('send_for_approve_btn')));
    await tester.tap(find.byKey(const Key('send_for_approve_btn')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Sending...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Record Payment for INV-00001'), findsNothing);
    expect(find.text('₹0.00'), findsOneWidget);
  });

  testWidgets(
      'Excess cash denomination highlights offending field, locks empty rows, clears via Clear/X, and AddCustomer enforces 10-digit mobile alert only after interaction',
      (WidgetTester tester) async {
    useMobileViewport(tester);
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );

    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // 1. Open Record Payment for INV-00001 via Notifications
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record payment'));
    await tester.pumpAndSettle();

    // No error alerts shown initially on untouched fields
    expect(find.byKey(const Key('payment_excess_inline_alert')), findsNothing);
    expect(find.text('Exceeds balance due — reduce or clear count'), findsNothing);

    // Enter '2' into ₹500 denomination (₹1,000.00 > ₹476.00 Balance due)
    await tester.enterText(find.byKey(const Key('denom_note_500')), '2');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('payment_excess_inline_alert')), findsOneWidget);
    expect(
      find.text('Exceeds balance due — reduce or clear count'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('clear_denom_note_500')), findsOneWidget);
    expect(find.byKey(const Key('clear_cash_denoms_btn')), findsOneWidget);
    expect(find.byKey(const Key('send_for_approve_btn')), findsOneWidget);

    // Unused row ₹200 and empty Coins tab are locked (AbsorbPointer absorbing: true)
    expect(
      find.ancestor(
        of: find.byKey(const Key('denom_note_200')),
        matching: find.byWidgetPredicate(
          (w) => w is AbsorbPointer && w.absorbing,
        ),
      ),
      findsAtLeastNWidgets(1),
    );
    await tester.tap(
      find.byKey(const Key('cash_tab_coins')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Coins Total'), findsNothing);

    // Clear offending ₹500 row via its X icon -> unlocks form and clears alert
    await tester.tap(find.byKey(const Key('clear_denom_note_500')));
    await tester.pumpAndSettle();
    expect(find.text('Exceeds balance due — reduce or clear count'), findsNothing);
    expect(find.byKey(const Key('payment_excess_inline_alert')), findsNothing);
    expect(find.byKey(const Key('send_for_approve_btn')), findsOneWidget);

    // Re-enter excess ₹500 count and clear via Clear button
    await tester.enterText(find.byKey(const Key('denom_note_500')), '2');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('payment_excess_inline_alert')), findsOneWidget);
    await tester.tap(find.byKey(const Key('clear_cash_denoms_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('payment_excess_inline_alert')), findsNothing);
    expect(find.byKey(const Key('send_for_approve_btn')), findsOneWidget);

    // Tap Upload -> invokes Android media permission/picker channel and attaches proof filename
    var calledMediaChannel = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PaymentProofPicker.channel, (call) async {
      if (call.method == 'pickPaymentProofImage') {
        calledMediaChannel = true;
        return 'proof_inv-00001.jpg';
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PaymentProofPicker.channel, null);
    });

    await tester.ensureVisible(find.text('Upload'));
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(calledMediaChannel, isTrue);
    expect(find.text('proof_inv-00001.jpg'), findsOneWidget);

    // Switch to Cheque -> no Cheque Date error initially, shows inline alert only on Send for Approve
    await tester.ensureVisible(
      find.byKey(const Key('payment_mode_dropdown_trigger')),
    );
    await tester.tap(find.byKey(const Key('payment_mode_dropdown_trigger')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cheque'));
    await tester.pumpAndSettle();
    expect(find.text('Please select Cheque Date'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('send_for_approve_btn')));
    await tester.tap(find.byKey(const Key('send_for_approve_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Please select Cheque Date'), findsOneWidget);

    // Close dialog and navigate to Add Customer
    await tester.ensureVisible(find.byTooltip('Close'));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add new customer'));
    await tester.pumpAndSettle();

    // No validation alerts before interaction
    expect(find.text('Display Name is required'), findsNothing);
    expect(find.text('Mobile number is required'), findsNothing);
    expect(find.text('Enter valid 10-digit number'), findsNothing);

    final mobileField = find.descendant(
      of: find.byKey(const Key('add_customer_mobile_input')),
      matching: find.byType(TextField),
    );
    await tester.enterText(mobileField, '12345');
    await tester.pumpAndSettle();
    expect(find.text('Enter valid 10-digit number'), findsOneWidget);

    // Non-digits & >10 digits are stripped/capped to 10 digits
    await tester.enterText(mobileField, '98765abc123456');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(mobileField).controller?.text,
      '9876512345',
    );
    expect(find.text('Enter valid 10-digit number'), findsNothing);
  });
}
