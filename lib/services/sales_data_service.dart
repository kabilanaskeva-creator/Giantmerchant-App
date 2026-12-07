import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/utils/formatters.dart';
import '../models/app_settings_model.dart';
import '../models/customer_model.dart';
import '../models/dashboard_summary_model.dart';
import '../models/employee_model.dart';
import '../models/invoice_model.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/payment_model.dart';
import '../models/product_model.dart';

/// Detailed breakdown of configured Order Buffer limit violations for a customer.
class OrderBufferCheckResult {
  const OrderBufferCheckResult({
    required this.parts,
    this.exceededOrderCount = false,
    this.exceededBalance = false,
  });

  final List<String> parts;
  final bool exceededOrderCount;
  final bool exceededBalance;

  bool get isExceeded => parts.isNotEmpty;
  String get summary => parts.join(' · ');
  String get summaryWithHint =>
      isExceeded ? '$summary. This order can only be sent for approval.' : '';
}

/// Central reactive state store for Giant Merchants sales operations.
class SalesDataService extends ChangeNotifier {
  SalesDataService({
    DateTime Function()? clock,
    bool initialAuthenticated = false,
  })  : _clock = clock ?? DateTime.now,
        _isAuthenticated = initialAuthenticated {
    final today = AppFormatters.dateOnly(_clock());
    _selectedRange = DateTimeRange(start: today, end: today);
    _seedInitialCatalogAndCustomers(today);
  }

  final DateTime Function() _clock;
  late DateTimeRange _selectedRange;
  bool _isAuthenticated;

  EmployeeModel _currentEmployee = const EmployeeModel(
    id: 'GM-EMP-042',
    name: 'Basha',
    role: 'Senior Sales Executive',
    phone: '+91 98401 44210',
    email: 'basha@giantmerchants.in',
    territory: 'Chennai & South Distribution',
  );

  final List<ProductModel> _products = const [
    ProductModel(
      id: 'prod-borbon',
      sku: '123',
      name: 'borbon',
      category: 'cookies',
      unit: 'box',
      mrp: 20.00,
      unitPrice: 200.00,
      sellingPrice: 198.00,
      tier1Price: 180.00,
      tier2Price: 188.00,
      tier3Price: 195.00,
      stockQuantity: 200,
      gstRate: 0.05,
    ),
  ];

  final List<CustomerModel> _customers = [];
  final List<OrderModel> _orders = [];
  final List<InvoiceModel> _invoices = [];
  final List<PaymentModel> _payments = [];
  final List<AppNotificationModel> _notifications = [];
  AppSettingsModel _settings = const AppSettingsModel();
  StagedOrderModel? _currentOrder;

  int _customerSequence = 9;
  int _orderSequence = 2;
  int _invoiceSequence = 2;
  int _paymentSequence = 5001;

  static const List<String> defaultBeats = [
    'TARAMANI -1',
    'VELACHERY -1',
    'KANCHIPURAM',
    'VELLORE',
    'CHENGALPATTU',
  ];

  void _seedInitialCatalogAndCustomers(DateTime today) {
    final primaryCustomer = CustomerModel(
      id: 'cust-1',
      customerCode: 'CUS-00001',
      shopName: 'Sri Murugan Stores',
      contactName: 'Karthik Subramanian',
      phone: '+91 9000000001',
      city: 'Chennai',
      address: 'Taramani',
      beat: 'TARAMANI -1',
      tier: CustomerTier.tier1,
      gstin: '33AABCS1429B1Z5',
      creditLimit: 100000,
      createdAt: today.subtract(const Duration(days: 14)),
    );

    final secondCustomer = CustomerModel(
      id: 'cust-2',
      customerCode: 'CUS-00002',
      shopName: 'Sri Lakshmi Super Market',
      contactName: 'Sundar Rajan',
      phone: '+91 98401 22310',
      city: 'Chennai',
      address: '15 Velachery Main Road',
      beat: 'VELACHERY -1',
      tier: CustomerTier.tier1,
      gstin: '33AABCL5521H1Z2',
      creditLimit: 120000,
      createdAt: today.subtract(const Duration(days: 12)),
    );

    _customers.addAll([
      primaryCustomer,
      secondCustomer,
      CustomerModel(
        id: 'cust-3',
        customerCode: 'CUS-00003',
        shopName: 'Annapurna Wholesale Mart',
        contactName: 'Ramesh Babu',
        phone: '+91 94440 88219',
        city: 'Chennai',
        address: '88 Bypass Road, Velachery',
        beat: 'VELACHERY -1',
        tier: CustomerTier.tier2,
        gstin: '33AAACA7821K1Z1',
        creditLimit: 150000,
        createdAt: today.subtract(const Duration(days: 9)),
      ),
      CustomerModel(
        id: 'cust-4',
        customerCode: 'CUS-00004',
        shopName: 'Velachery Food Bazar',
        contactName: 'Prakash Raj',
        phone: '+91 98409 77812',
        city: 'Chennai',
        address: '12 Vijayanagar Bus Stand',
        beat: 'VELACHERY -1',
        tier: CustomerTier.tier3,
        creditLimit: 60000,
        createdAt: today.subtract(const Duration(days: 7)),
      ),
      CustomerModel(
        id: 'cust-5',
        customerCode: 'CUS-00005',
        shopName: 'Kanchipuram Wholesale Mart',
        contactName: 'Senthil Nathan',
        phone: '+91 94432 51092',
        city: 'Kanchipuram',
        address: '18 Gandhi Salai, Near Market',
        beat: 'KANCHIPURAM',
        tier: CustomerTier.tier2,
        creditLimit: 110000,
        createdAt: today.subtract(const Duration(days: 6)),
      ),
      CustomerModel(
        id: 'cust-6',
        customerCode: 'CUS-00006',
        shopName: 'Balaji Provision Store',
        contactName: 'Vignesh Kumar',
        phone: '+91 97901 66402',
        city: 'Kanchipuram',
        address: '92 Nellukara Street',
        beat: 'KANCHIPURAM',
        tier: CustomerTier.tier3,
        creditLimit: 50000,
        createdAt: today.subtract(const Duration(days: 5)),
      ),
      CustomerModel(
        id: 'cust-7',
        customerCode: 'CUS-00007',
        shopName: 'Royal Spice Traders',
        contactName: 'Imran Khan',
        phone: '+91 97890 34118',
        city: 'Vellore',
        address: '7 Long Bazaar Street',
        beat: 'VELLORE',
        tier: CustomerTier.tier2,
        creditLimit: 75000,
        createdAt: today.subtract(const Duration(days: 4)),
      ),
      CustomerModel(
        id: 'cust-8',
        customerCode: 'CUS-00008',
        shopName: 'Green Valley Foods',
        contactName: 'Meenakshi Sundaram',
        phone: '+91 99401 66712',
        city: 'Chengalpattu',
        address: '104 GST Main Road',
        beat: 'CHENGALPATTU',
        tier: CustomerTier.tier3,
        creditLimit: 80000,
        createdAt: today.subtract(const Duration(days: 2)),
      ),
    ]);

    _orders.add(
      OrderModel(
        id: 'ord-seed-1',
        orderNumber: 'ORD-00001',
        customer: primaryCustomer,
        items: [
          OrderItemModel(
            product: _products[0],
            quantity: 2,
            unitRate: 70.00,
          ),
        ],
        status: OrderStatus.outForDelivery,
        createdAt: DateTime(2026, 11, 2, 10, 30),
      ),
    );

    const seedCookie1 = ProductModel(
      id: 'seed-choc-biscuit',
      sku: '101',
      name: 'Chocolate Cream Biscuit 100g',
      category: 'Biscuits',
      unit: 'Pcs',
      mrp: 30.00,
      unitPrice: 28.00,
      tier1Price: 28.00,
      tier2Price: 28.00,
      tier3Price: 28.00,
      gstRate: 0.18,
    );
    const seedCookie2 = ProductModel(
      id: 'seed-van-biscuit',
      sku: '102',
      name: 'Vanilla Cream Biscuit 150g',
      category: 'Biscuits',
      unit: 'Pcs',
      mrp: 35.00,
      unitPrice: 30.00,
      tier1Price: 30.00,
      tier2Price: 30.00,
      tier3Price: 30.00,
      gstRate: 0.18,
    );
    const seedCookie3 = ProductModel(
      id: 'seed-choco-chip',
      sku: '103',
      name: 'Choco Chip Cookies 150g',
      category: 'Cookies',
      unit: 'Pcs',
      mrp: 60.00,
      unitPrice: 50.00,
      tier1Price: 50.00,
      tier2Price: 50.00,
      tier3Price: 50.00,
      gstRate: 0.18,
    );

    _invoices.add(
      InvoiceModel(
        id: 'inv-seed-1',
        invoiceNumber: 'INV-00001',
        orderNumber: 'ORD-00001',
        customer: secondCustomer,
        amount: 576.00,
        issuedAt: DateTime(2026, 11, 23, 10, 39),
        orderId: 'ord-seed-inv1',
        statusLabel: 'SENT',
        sentBy: 'Admin',
        roundingAdjustment: 0.16,
        items: const [
          OrderItemModel(product: seedCookie1, quantity: 1, unitRate: 28.00),
          OrderItemModel(product: seedCookie2, quantity: 12, unitRate: 30.00),
          OrderItemModel(product: seedCookie3, quantity: 2, unitRate: 50.00),
        ],
      ),
    );

    _payments.add(
      PaymentModel(
        id: 'pay-seed-1',
        receiptNumber: 'RCP-5000',
        customer: secondCustomer,
        amount: 100.00,
        mode: PaymentMode.cash,
        collectedAt: DateTime(2026, 11, 23, 16, 0),
        orderId: 'ord-seed-1',
        invoiceId: 'inv-seed-1',
        depositTo: 'CASH PAYMENT',
      ),
    );

    _notifications.add(
      AppNotificationModel(
        id: 'notif-1',
        title: 'November Wholesale Price List Updated',
        message:
            'Giant Merchants Food Products festive rates for Basmati Rice & Cold-Pressed Oils are now active.',
        createdAt: _clock(),
      ),
    );
  }

  DateTime get now => _clock();
  DateTimeRange get selectedRange => _selectedRange;
  bool get isAuthenticated => _isAuthenticated;
  EmployeeModel get currentEmployee => _currentEmployee;
  List<ProductModel> get products => List.unmodifiable(_products);
  List<CustomerModel> get customers => List.unmodifiable(_customers);

  List<String> get beats {
    final ordered = <String>[...defaultBeats];
    for (final c in _customers) {
      if (c.beat.isNotEmpty && !ordered.contains(c.beat)) {
        ordered.add(c.beat);
      }
    }
    return List.unmodifiable(ordered);
  }

  List<CustomerModel> customersInBeat(String beat) =>
      _customers.where((c) => c.beat == beat).toList();
  List<OrderModel> get orders => List.unmodifiable(_orders);
  StagedOrderModel? get currentOrder => _currentOrder;
  List<InvoiceModel> get invoices => List.unmodifiable(_invoices);
  List<PaymentModel> get payments => List.unmodifiable(_payments);
  List<AppNotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  AppSettingsModel get settings => _settings;

  List<OrderModel> ordersForCustomer(String customerId) =>
      _orders.where((o) => o.customer.id == customerId).toList(growable: false);

  List<InvoiceModel> invoicesForCustomer(String customerId) => _invoices
      .where((i) => i.customer.id == customerId)
      .toList(growable: false);

  double paidAmountForInvoice(String invoiceId) {
    return _payments
        .where((p) => p.invoiceId == invoiceId)
        .fold<double>(0.0, (sum, p) => sum + p.amount);
  }

  double outstandingForInvoice(InvoiceModel invoice) {
    final diff = invoice.amount - paidAmountForInvoice(invoice.id);
    return diff > 0.01 ? diff : 0.0;
  }

  int pendingInvoiceCountForCustomer(String customerId) {
    return invoicesForCustomer(customerId)
        .where((inv) => outstandingForInvoice(inv) > 0.01)
        .length;
  }

  int get pendingInvoicesCount =>
      _invoices.where((inv) => outstandingForInvoice(inv) > 0.01).length;

  double invoiceOutstandingForCustomer(String customerId) {
    return invoicesForCustomer(customerId).fold<double>(
      0.0,
      (sum, inv) => sum + outstandingForInvoice(inv),
    );
  }

  double availableCreditForCustomer(String customerId) {
    if (_settings.enableMaxOutstandingBalance &&
        _settings.maxOutstandingBalance != null &&
        _settings.maxOutstandingBalance! > 0) {
      return math.max(
        0.0,
        _settings.maxOutstandingBalance! -
            invoiceOutstandingForCustomer(customerId),
      );
    }
    return 0.0;
  }

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  bool get isSelectedRangeToday {
    final today = AppFormatters.dateOnly(_clock());
    return AppFormatters.isSameDay(_selectedRange.start, today) &&
        AppFormatters.isSameDay(_selectedRange.end, today);
  }

  /// Computes KPI totals and day-by-day summary strictly for `selectedRange`.
  DashboardMetrics get metrics {
    final placedInRange = _orders
        .where(
          (o) =>
              o.status.isPlaced &&
              AppFormatters.isWithinRange(o.createdAt, _selectedRange),
        )
        .toList();

    final draftsInRange = _orders
        .where(
          (o) =>
              o.status == OrderStatus.draft &&
              AppFormatters.isWithinRange(o.createdAt, _selectedRange),
        )
        .toList();

    final paymentsInRange = _payments
        .where((p) => AppFormatters.isWithinRange(p.collectedAt, _selectedRange))
        .toList();

    final placedOrderAmount = placedInRange.fold<double>(
      0.0,
      (sum, o) => sum + o.totalAmount,
    );
    final collectedAmount = paymentsInRange.fold<double>(
      0.0,
      (sum, p) => sum + p.amount,
    );

    final Map<DateTime, List<OrderModel>> ordersByDay = {};
    for (final order in placedInRange) {
      final day = AppFormatters.dateOnly(order.createdAt);
      ordersByDay.putIfAbsent(day, () => []).add(order);
    }

    final Map<DateTime, List<PaymentModel>> paymentsByDay = {};
    for (final payment in paymentsInRange) {
      final day = AppFormatters.dateOnly(payment.collectedAt);
      paymentsByDay.putIfAbsent(day, () => []).add(payment);
    }

    final allDays = <DateTime>{...ordersByDay.keys, ...paymentsByDay.keys}.toList()
      ..sort((a, b) => b.compareTo(a));

    final summaries = allDays
        .map(
          (day) => DailyActivitySummary(
            date: day,
            placedOrders: ordersByDay[day] ?? const [],
            payments: paymentsByDay[day] ?? const [],
          ),
        )
        .toList();

    return DashboardMetrics(
      placedOrderAmount: placedOrderAmount,
      placedOrderCount: placedInRange.length,
      collectedAmount: collectedAmount,
      collectedCount: paymentsInRange.length,
      draftOrderCount: draftsInRange.length,
      dailySummaries: summaries,
    );
  }

  double outstandingBalanceForCustomer(String customerId) {
    final totalBilled = _orders
        .where((o) => o.customer.id == customerId && o.status.isPlaced)
        .fold<double>(0.0, (sum, o) => sum + o.totalAmount);
    final totalPaid = _payments
        .where((p) => p.customer.id == customerId)
        .fold<double>(0.0, (sum, p) => sum + p.amount);
    final diff = totalBilled - totalPaid;
    return diff > 0 ? diff : 0.0;
  }

  int orderCountForCustomer(String customerId) {
    return _orders
        .where((o) => o.customer.id == customerId && o.status.isPlaced)
        .length;
  }

  void updateDateRange(DateTimeRange range) {
    _selectedRange = DateTimeRange(
      start: AppFormatters.dateOnly(range.start),
      end: AppFormatters.dateOnly(range.end),
    );
    notifyListeners();
  }

  void resetDateRangeToToday() {
    final today = AppFormatters.dateOnly(_clock());
    _selectedRange = DateTimeRange(start: today, end: today);
    notifyListeners();
  }

  CustomerModel addCustomer({
    required String shopName,
    String contactName = '',
    required String phone,
    String city = '',
    String address = '',
    String pinCode = '',
    String beat = 'TARAMANI -1',
    CustomerTier tier = CustomerTier.tier1,
    String gstTreatment = 'Unregistered Business',
    String gstin = '',
    double creditLimit = 50000,
  }) {
    final resolvedBeat = beat.trim().isEmpty ? 'TARAMANI -1' : beat.trim();
    final code = 'CUS-${(_customerSequence++).toString().padLeft(5, '0')}';
    final customer = CustomerModel(
      id: 'cust-${DateTime.now().microsecondsSinceEpoch}',
      customerCode: code,
      shopName: shopName.trim(),
      contactName: contactName.trim(),
      phone: phone.trim(),
      city: city.trim().isEmpty ? resolvedBeat : city.trim(),
      address: address.trim(),
      pinCode: pinCode.trim(),
      beat: resolvedBeat,
      tier: tier,
      gstTreatment: gstTreatment.trim().isEmpty
          ? 'Unregistered Business'
          : gstTreatment.trim(),
      gstin: gstin.trim(),
      creditLimit: creditLimit,
      createdAt: _clock(),
    );
    _customers.insert(0, customer);
    notifyListeners();
    return customer;
  }

  void stageCurrentOrder({
    required CustomerModel customer,
    required List<OrderItemModel> items,
    String notes = '',
  }) {
    final total = items.fold<double>(
      0.0,
      (sum, item) => sum + item.lineTotal,
    );
    final buffer = checkOrderBufferDetail(customer, total);
    _currentOrder = StagedOrderModel(
      customer: customer,
      items: List.unmodifiable(items),
      notes: notes.trim(),
      isApproved: false,
      limitViolationMessage: buffer.isExceeded ? buffer.summary : null,
    );
    notifyListeners();
  }

  void approveCurrentOrder() {
    final staged = _currentOrder;
    if (staged == null || staged.isApproved) return;
    _currentOrder = staged.copyWith(isApproved: true);
    notifyListeners();
  }

  void clearCurrentOrder() {
    if (_currentOrder == null) return;
    _currentOrder = null;
    notifyListeners();
  }

  OrderModel? commitCurrentOrder({required OrderStatus status}) {
    final staged = _currentOrder;
    if (staged == null) return null;
    final order = createOrder(
      customer: staged.customer,
      items: staged.items,
      status: status,
      notes: staged.notes,
    );
    _currentOrder = null;
    notifyListeners();
    return order;
  }

  OrderModel createOrder({
    required CustomerModel customer,
    required List<OrderItemModel> items,
    required OrderStatus status,
    String notes = '',
  }) {
    final seq = (_orderSequence++).toString().padLeft(5, '0');
    final orderNumber = status == OrderStatus.draft ? 'DRF-$seq' : 'ORD-$seq';
    final createdAt = _clock();
    final order = OrderModel(
      id: 'ord-${DateTime.now().microsecondsSinceEpoch}',
      orderNumber: orderNumber,
      customer: customer,
      items: List.unmodifiable(items),
      status: status,
      createdAt: createdAt,
      notes: notes.trim(),
    );
    _orders.insert(0, order);
    if (status.isPlaced) {
      final inv = _ensureInvoiceForOrder(order);
      _addOrderPlacedNotification(order, invoiceId: inv.id);
    }
    notifyListeners();
    return order;
  }

  InvoiceModel? invoiceByOrderId(String orderId) {
    final idx = _invoices.indexWhere((inv) => inv.orderId == orderId);
    return idx == -1 ? null : _invoices[idx];
  }

  InvoiceModel _ensureInvoiceForOrder(OrderModel order) {
    final existingIdx = _invoices.indexWhere((inv) => inv.orderId == order.id);
    if (existingIdx != -1) return _invoices[existingIdx];
    final seq = (_invoiceSequence++).toString().padLeft(5, '0');
    final created = InvoiceModel(
      id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
      invoiceNumber: 'INV-$seq',
      orderNumber: order.orderNumber,
      customer: order.customer,
      amount: order.totalAmount,
      issuedAt: order.createdAt,
      orderId: order.id,
      items: order.items,
      statusLabel:
          order.status == OrderStatus.sent ? 'SENT' : order.status.label.toUpperCase(),
      sentBy: _currentEmployee.name,
    );
    _invoices.insert(0, created);
    return created;
  }

  void _addOrderPlacedNotification(OrderModel order, {String? invoiceId}) {
    _notifications.insert(
      0,
      AppNotificationModel(
        id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Order Placed Successfully',
        message:
            '${order.orderNumber} for ${order.customer.shopName} (${AppFormatters.formatCurrency(order.totalAmount)}) has been placed.',
        createdAt: _clock(),
        orderId: order.id,
        invoiceId: invoiceId,
        customerId: order.customer.id,
      ),
    );
  }

  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    final current = _orders[index];
    if (current.status == newStatus) return;
    final wasDraft = current.status == OrderStatus.draft;
    final updatedNumber = (wasDraft && newStatus.isPlaced)
        ? current.orderNumber.replaceFirst('DRF-', 'ORD-')
        : current.orderNumber;
    final updatedOrder = current.copyWith(
      status: newStatus,
      orderNumber: updatedNumber,
      createdAt: wasDraft ? _clock() : current.createdAt,
    );
    _orders[index] = updatedOrder;
    if (newStatus.isPlaced) {
      final inv = _ensureInvoiceForOrder(updatedOrder);
      final invIndex = _invoices.indexWhere((i) => i.orderId == orderId);
      if (invIndex != -1 && newStatus == OrderStatus.invoice) {
        _invoices[invIndex] =
            _invoices[invIndex].copyWith(statusLabel: 'INVOICED');
      }
      if (wasDraft) {
        _addOrderPlacedNotification(updatedOrder, invoiceId: inv.id);
      }
    }
    notifyListeners();
  }

  void convertDraftToPlaced(String orderId) {
    updateOrderStatus(orderId, OrderStatus.sent);
  }

  PaymentModel recordPayment({
    required CustomerModel customer,
    required double amount,
    required PaymentMode mode,
    String? orderId,
    String? invoiceId,
    String reference = '',
    String depositTo = 'CASH PAYMENT',
    String proofName = '',
    String notes = '',
    DateTime? collectedAt,
  }) {
    final payment = PaymentModel(
      id: 'pay-${DateTime.now().microsecondsSinceEpoch}',
      receiptNumber: 'RCP-${_paymentSequence++}',
      customer: customer,
      amount: amount,
      mode: mode,
      collectedAt: collectedAt ?? _clock(),
      orderId: orderId,
      invoiceId: invoiceId,
      reference: reference.trim(),
      depositTo: depositTo,
      proofName: proofName.trim(),
      notes: notes.trim(),
    );
    _payments.insert(0, payment);
    notifyListeners();
    return payment;
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void signIn({String? employeeName}) {
    if (employeeName != null && employeeName.trim().isNotEmpty) {
      _currentEmployee = _currentEmployee.copyWith(name: employeeName.trim());
    }
    _isAuthenticated = true;
    notifyListeners();
  }

  void updateSettings(AppSettingsModel updated) {
    _settings = updated;
    notifyListeners();
  }

  /// Returns the minimum allowed unit rate for [product] under [tier],
  /// using any configured Settings -> Product Pricing limit or the product default.
  double lowestPriceLimitForProduct(ProductModel product, CustomerTier tier) {
    return _settings.tierLowestPriceLimits[tier]?[product.id] ??
        product.priceForTier(tier);
  }

  /// Updates (or clears when [limit] is null) the minimum price limit for a
  /// specific [tier] and [productId].
  void updateProductLowestPrice(
    CustomerTier tier,
    String productId,
    double? limit,
  ) {
    final updatedMap = <CustomerTier, Map<String, double>>{
      for (final entry in _settings.tierLowestPriceLimits.entries)
        entry.key: Map<String, double>.from(entry.value),
    };
    final tierMap = updatedMap.putIfAbsent(tier, () => <String, double>{});
    if (limit == null) {
      tierMap.remove(productId);
    } else {
      tierMap[productId] = limit;
    }
    _settings = _settings.copyWith(tierLowestPriceLimits: updatedMap);
    notifyListeners();
  }

  /// Resets all customized minimum price limits for [tier] to catalog defaults.
  void resetProductLowestPrices(CustomerTier tier) {
    final updatedMap = <CustomerTier, Map<String, double>>{
      for (final entry in _settings.tierLowestPriceLimits.entries)
        if (entry.key != tier) entry.key: Map<String, double>.from(entry.value),
    };
    _settings = _settings.copyWith(tierLowestPriceLimits: updatedMap);
    notifyListeners();
  }

  /// Checks whether placing a new order for [customer] violates the configured
  /// Order Buffer limits (`Max outstanding invoice` or `Max outstanding balance`).
  OrderBufferCheckResult checkOrderBufferDetail(
    CustomerModel customer,
    double newOrderAmount,
  ) {
    final parts = <String>[];
    bool exceededCount = false;
    bool exceededBalance = false;

    if (_settings.enableMaxOutstandingInvoice &&
        _settings.maxOutstandingInvoice != null &&
        _settings.maxOutstandingInvoice! > 0) {
      final currentCount = orderCountForCustomer(customer.id);
      if (currentCount >= _settings.maxOutstandingInvoice!) {
        exceededCount = true;
        parts.add(
          '$currentCount outstanding order${currentCount == 1 ? '' : 's'} – limit is ${_settings.maxOutstandingInvoice}',
        );
      }
    }

    if (_settings.enableMaxOutstandingBalance &&
        _settings.maxOutstandingBalance != null &&
        _settings.maxOutstandingBalance! > 0) {
      final currentBalance = outstandingBalanceForCustomer(customer.id);
      final projected = currentBalance + newOrderAmount;
      if (projected > _settings.maxOutstandingBalance!) {
        exceededBalance = true;
        parts.add(
          'Outstanding balance would be ${AppFormatters.formatCurrency(projected)} – limit is ${AppFormatters.formatCurrency(_settings.maxOutstandingBalance!)}',
        );
      }
    }

    return OrderBufferCheckResult(
      parts: parts,
      exceededOrderCount: exceededCount,
      exceededBalance: exceededBalance,
    );
  }

  /// Checks whether placing a new order for [customer] violates the configured
  /// Order Buffer limits (`Max outstanding invoice` or `Max outstanding balance`).
  String? checkOrderBufferViolation(
    CustomerModel customer,
    double newOrderAmount,
  ) {
    final detail = checkOrderBufferDetail(customer, newOrderAmount);
    return detail.isExceeded ? detail.summaryWithHint : null;
  }

  void updateEmployeeProfile({
    String? name,
    String? phone,
    String? territory,
  }) {
    _currentEmployee = _currentEmployee.copyWith(
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : null,
      phone: (phone != null && phone.trim().isNotEmpty) ? phone.trim() : null,
      territory: (territory != null && territory.trim().isNotEmpty)
          ? territory.trim()
          : null,
    );
    notifyListeners();
  }
}

/// InheritedNotifier providing [SalesDataService] down the widget tree.
class SalesScope extends InheritedNotifier<SalesDataService> {
  const SalesScope({
    super.key,
    required SalesDataService service,
    required super.child,
  }) : super(notifier: service);

  static SalesDataService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SalesScope>();
    assert(scope != null, 'No SalesScope found in context.');
    return scope!.notifier!;
  }
}
