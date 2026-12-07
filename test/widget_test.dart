import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sales_employee_app/core/theme/app_theme.dart';
import 'package:sales_employee_app/main.dart';
import 'package:sales_employee_app/models/customer_model.dart';
import 'package:sales_employee_app/services/sales_data_service.dart';

void main() {
  DateTime fixedAfternoon() => DateTime(2026, 11, 28, 15, 24);

  testWidgets(
      'Home dashboard has clean sidebar without Additional section and default Tier 1-3 + Order Buffer limits active',
      (WidgetTester tester) async {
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

    // App bar title, hamburger menu, badge count, and exact logo image widget
    expect(find.text('Giant Merchants'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    // Greeting hero card
    expect(find.text('Good afternoon,'), findsOneWidget);
    expect(find.text('Basha'), findsOneWidget);
    expect(find.text('Saturday, 28 November 2026'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);

    // Quick actions
    expect(find.text('New Order'), findsOneWidget);
    expect(find.text('Add Customer'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('My Orders'), findsOneWidget);

    // Bottom navigation footer must not appear on Home dashboard
    expect(find.text('Sales Order'), findsNothing);
    expect(find.text('Orders'), findsNothing);
    expect(find.text('Profile'), findsNothing);

    // Today KPI section and date range
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('28/11/26'), findsNWidgets(2));
    expect(find.text('₹0.00'), findsNWidgets(2));
    expect(find.text('0 orders placed'), findsOneWidget);
    expect(find.text('Collected (0)'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Draft orders'), findsOneWidget);

    // Day by day empty state
    expect(find.text('Day by day'), findsOneWidget);
    expect(find.text('No orders or payments on this date'), findsOneWidget);

    // Attendance must not appear anywhere
    expect(find.textContaining('Attendance'), findsNothing);

    // Open hamburger menu drawer: only WORKSPACE + Sign Out remain (no ADDITIONAL or Settings)
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('WORKSPACE'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Sales Order'), findsOneWidget);
    expect(find.text('Customers'), findsWidgets);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);

    expect(find.text('ADDITIONAL'), findsNothing);
    expect(find.text('Notifications'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Collected Payments'), findsNothing);
    expect(find.text('Record Payment'), findsNothing);
    expect(find.textContaining('Attendance'), findsNothing);

    // Close drawer via Profile -> verify Profile & default Order Buffer settings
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
    expect(find.text('Take Order'), findsOneWidget);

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

    // Selecting customer immediately shows inline catalog UI with ₹198.00 discounted price & ₹200.00 strikethrough
    expect(
      find.text('Tier 1 customer – Tier 1 lowest prices apply'),
      findsOneWidget,
    );
    expect(find.text('Order limit exceeded'), findsOneWidget);
    expect(find.text('cookies'), findsOneWidget);
    expect(find.text('1 products'), findsOneWidget);
    expect(find.text('borbon'), findsOneWidget);
    expect(find.text('SKU: 123 · MRP ₹20.00'), findsOneWidget);
    expect(find.text('Tier 1 · ₹180.00'), findsOneWidget);
    expect(find.text('₹198.00'), findsOneWidget);
    expect(find.text('₹200.00'), findsOneWidget);
    expect(find.text('Stock: 200 box'), findsOneWidget);
    expect(find.text('Mark Order'), findsOneWidget);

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
    expect(find.text('GIANT MERCHANTS'), findsOneWidget);
    expect(find.text('Sales order'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
    await tester.tap(find.text('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Sub Total'), findsOneWidget);
    expect(find.text('Round Off'), findsOneWidget);

    // Clicking top-left < (or Android back) from OrderDetailsScreen opens CustomerDetailsScreen directly on Invoice tab
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Sri Murugan Stores'), findsOneWidget);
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

    // System back from pushed screen goes back to Dashboard (never exits app)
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

    expect(find.text('Shop / Customer name'), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
    expect(find.text('Beat / Area'), findsOneWidget);
    expect(find.text('GST Treatment'), findsOneWidget);
    expect(find.text('Unregistered Business'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
    expect(find.text('Pin code'), findsOneWidget);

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
    await tester.enterText(
      find.byKey(const Key('add_customer_address_input')),
      '12 Taramani Main Road',
    );
    await tester.enterText(
      find.byKey(const Key('add_customer_pincode_input')),
      '600113',
    );

    await tester.ensureVisible(find.text('Tier 1'));
    await tester.tap(find.text('Tier 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tier 2').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Customer'));
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    // Returned to New Sales Order with TARAMANI -1 (2), Tier 2 selected, and inline catalog visible
    expect(find.text('TARAMANI -1 (2)'), findsOneWidget);
    expect(find.text('Kaveri Provision Store (TARAMANI -1)'), findsOneWidget);
    expect(
      find.text('Tier 2 customer – Tier 2 wholesale prices apply'),
      findsOneWidget,
    );
    expect(find.text('Tier 2 · ₹188.00'), findsOneWidget);
  });

  testWidgets(
      'App opens on Splash then Login page, navigates to Dashboard after sign in, and returns to Login on logout',
      (WidgetTester tester) async {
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
    await tester.pumpAndSettle();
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
    await tester.pump(const Duration(milliseconds: 500));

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
      'Navigating to Customers, Orders, Profile, and Settings returns cleanly to Dashboard with hamburger menu',
      (WidgetTester tester) async {
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    // Go to Customers -> shows back chevron -> return to Dashboard -> hamburger visible
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    // Go to My Orders -> shows back chevron -> return to Dashboard -> hamburger visible
    await tester.tap(find.text('My Orders'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    // Open hamburger -> go to Profile -> return -> hamburger still opens drawer
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Employee ID'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
  });

  testWidgets(
      'Default Tier 1-3 lowest price limits trigger red alert tag and blur Mark Order without opening Settings',
      (WidgetTester tester) async {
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
    expect(find.text('Sri Murugan Stores'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('1 order placed'), findsOneWidget);
  });

  testWidgets(
      'Customer Details Invoice tab supports Record Payment modal and invoice generation from Order Details',
      (WidgetTester tester) async {
    final service = SalesDataService(
      clock: fixedAfternoon,
      initialAuthenticated: true,
    );
    await tester.pumpWidget(
      GiantMerchantsApp(service: service, skipSplash: true),
    );
    await tester.pumpAndSettle();

    // Open Customers directory and tap Sri Lakshmi Super Market (seeded INV-00001 ₹576, ₹476 due)
    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sri Lakshmi Super Market'));
    await tester.pumpAndSettle();

    expect(find.text('CUS-00002 · VELACHERY -1'), findsOneWidget);
    expect(find.text('₹476.00'), findsOneWidget);
    expect(find.text('Outstanding'), findsOneWidget);

    // Switch to Invoice tab -> verify row -> tap INV-00001 row to open InvoiceDetailsScreen
    await tester.tap(find.text('Invoice'));
    await tester.pumpAndSettle();
    expect(find.text('INVOICES'), findsOneWidget);
    expect(find.text('INV-00001'), findsOneWidget);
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
    expect(find.text('Amount Received'), findsOneWidget);
    expect(find.text('Payment Date'), findsOneWidget);
    expect(find.text('Payment Mode'), findsOneWidget);
    expect(find.text('Deposit To'), findsOneWidget);

    // Record partial payment of ₹200 -> remaining due drops to ₹276.00
    await tester.enterText(
      find.widgetWithText(TextFormField, '476.00'),
      '200',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('₹276.00'), findsOneWidget);

    // Return back to CustomerDetailsScreen and verify updated row balance
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    expect(find.text('₹276.00'), findsOneWidget);
    expect(find.text('Outstanding ₹276.00'), findsOneWidget);

    // Navigate back to Dashboard -> My Orders -> open ORD-00001 -> mark Invoiced
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Orders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ORD-00001'));
    await tester.pumpAndSettle();

    expect(find.text('ORD-00001'), findsOneWidget);
    await tester.tap(find.text('Invoiced'));
    await tester.pumpAndSettle();
    expect(find.text('Generated'), findsOneWidget);
  });

  testWidgets(
      'Default Order Buffer limits show Order limit exceeded alert and 2-second Send for Approval unlocks Place Order',
      (WidgetTester tester) async {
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

    // Add 1 borbon box (₹207.90 + existing ₹147 = ₹354.90 > ₹100, 1 order >= 1)
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('new_order_limit_exceeded_banner')),
      findsOneWidget,
    );
    expect(find.text('Order limit exceeded'), findsOneWidget);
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
}
