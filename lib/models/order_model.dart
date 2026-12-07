import 'customer_model.dart';
import 'product_model.dart';

enum OrderStatus { sent, draft, outForDelivery, invoice }

extension OrderStatusInfo on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.sent:
        return 'Sent';
      case OrderStatus.draft:
        return 'Draft';
      case OrderStatus.outForDelivery:
        return 'Out for delivery';
      case OrderStatus.invoice:
        return 'Invoice';
    }
  }

  bool get isPlaced => this != OrderStatus.draft;
}

/// Single product line inside a sales order.
class OrderItemModel {
  const OrderItemModel({
    required this.product,
    required this.quantity,
    this.unitRate,
  });

  final ProductModel product;
  final int quantity;
  final double? unitRate;

  double get effectiveRate => unitRate ?? product.unitPrice;

  double get lineSubtotal => effectiveRate * quantity;

  double get gstAmount => lineSubtotal * product.gstRate;

  double get lineTotal => lineSubtotal + gstAmount;
}

/// Active order staged from New Sales Order (`Mark Order`) for review
/// on My Orders before clicking `Save as Draft` or `Place Order`.
class StagedOrderModel {
  const StagedOrderModel({
    required this.customer,
    required this.items,
    this.notes = '',
    this.isApproved = false,
    this.limitViolationMessage,
  });

  final CustomerModel customer;
  final List<OrderItemModel> items;
  final String notes;
  final bool isApproved;
  final String? limitViolationMessage;

  StagedOrderModel copyWith({
    CustomerModel? customer,
    List<OrderItemModel>? items,
    String? notes,
    bool? isApproved,
    String? limitViolationMessage,
    bool clearLimitViolation = false,
  }) {
    return StagedOrderModel(
      customer: customer ?? this.customer,
      items: items ?? this.items,
      notes: notes ?? this.notes,
      isApproved: isApproved ?? this.isApproved,
      limitViolationMessage: clearLimitViolation
          ? null
          : (limitViolationMessage ?? this.limitViolationMessage),
    );
  }

  double get subtotalAmount =>
      items.fold<double>(0.0, (sum, item) => sum + item.lineSubtotal);

  double get totalGstAmount =>
      items.fold<double>(0.0, (sum, item) => sum + item.gstAmount);

  double get totalAmount =>
      items.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  Map<String, int> get quantitiesMap => {
        for (final item in items) item.product.id: item.quantity,
      };

  Map<String, double> get customRatesMap => {
        for (final item in items) item.product.id: item.effectiveRate,
      };
}

/// Customer order (Sent, Draft, Out for delivery, or Invoice).
class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customer,
    required this.items,
    required this.status,
    required this.createdAt,
    this.notes = '',
  });

  final String id;
  final String orderNumber;
  final CustomerModel customer;
  final List<OrderItemModel> items;
  final OrderStatus status;
  final DateTime createdAt;
  final String notes;

  double get subtotalAmount =>
      items.fold<double>(0.0, (sum, item) => sum + item.lineSubtotal);

  double get totalGstAmount =>
      items.fold<double>(0.0, (sum, item) => sum + item.gstAmount);

  double get totalAmount =>
      items.fold<double>(0.0, (sum, item) => sum + item.lineTotal);

  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    CustomerModel? customer,
    List<OrderItemModel>? items,
    OrderStatus? status,
    DateTime? createdAt,
    String? notes,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customer: customer ?? this.customer,
      items: items ?? this.items,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }
}
