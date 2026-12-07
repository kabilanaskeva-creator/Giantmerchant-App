import 'customer_model.dart';
import 'order_model.dart';

class InvoiceModel {
  const InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.orderNumber,
    required this.customer,
    required this.amount,
    required this.issuedAt,
    this.orderId,
    this.initialPaidAmount = 0.0,
    this.items = const [],
    this.statusLabel = 'SENT',
    this.sentBy = 'Admin',
    this.roundingAdjustment = 0.0,
  });

  final String id;
  final String invoiceNumber;
  final String orderNumber;
  final CustomerModel customer;
  final double amount;
  final DateTime issuedAt;
  final String? orderId;
  final double initialPaidAmount;
  final List<OrderItemModel> items;
  final String statusLabel;
  final String sentBy;
  final double roundingAdjustment;

  int get totalQuantity => items.isNotEmpty
      ? items.fold<int>(0, (sum, item) => sum + item.quantity)
      : 1;

  double get subtotalAmount => items.isNotEmpty
      ? items.fold<double>(0.0, (sum, item) => sum + item.lineSubtotal)
      : (amount / 1.05);

  double get totalGstAmount => items.isNotEmpty
      ? items.fold<double>(0.0, (sum, item) => sum + item.gstAmount)
      : (amount - subtotalAmount);

  double get gstRatePercent =>
      items.isNotEmpty ? (items.first.product.gstRate * 100) : 5.0;

  InvoiceModel copyWith({
    String? statusLabel,
    List<OrderItemModel>? items,
    double? amount,
  }) {
    return InvoiceModel(
      id: id,
      invoiceNumber: invoiceNumber,
      orderNumber: orderNumber,
      customer: customer,
      amount: amount ?? this.amount,
      issuedAt: issuedAt,
      orderId: orderId,
      initialPaidAmount: initialPaidAmount,
      items: items ?? this.items,
      statusLabel: statusLabel ?? this.statusLabel,
      sentBy: sentBy,
      roundingAdjustment: roundingAdjustment,
    );
  }
}
