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
    this.dueDate,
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
  final DateTime? dueDate;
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

  /// Effective due date, derived from [dueDate] or the customer's payment terms.
  DateTime get effectiveDueDate {
    if (dueDate != null) return dueDate!;
    switch (customer.paymentTerms) {
      case 'Net 15':
        return issuedAt.add(const Duration(days: 15));
      case 'Net 30':
        return issuedAt.add(const Duration(days: 30));
      case 'Net 45':
        return issuedAt.add(const Duration(days: 45));
      case 'Net 60':
        return issuedAt.add(const Duration(days: 60));
      default:
        return issuedAt;
    }
  }

  InvoiceModel copyWith({
    CustomerModel? customer,
    String? statusLabel,
    List<OrderItemModel>? items,
    double? amount,
    DateTime? dueDate,
  }) {
    return InvoiceModel(
      id: id,
      invoiceNumber: invoiceNumber,
      orderNumber: orderNumber,
      customer: customer ?? this.customer,
      amount: amount ?? this.amount,
      issuedAt: issuedAt,
      dueDate: dueDate ?? this.dueDate,
      orderId: orderId,
      initialPaidAmount: initialPaidAmount,
      items: items ?? this.items,
      statusLabel: statusLabel ?? this.statusLabel,
      sentBy: sentBy,
      roundingAdjustment: roundingAdjustment,
    );
  }
}
