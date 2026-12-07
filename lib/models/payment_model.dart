import 'customer_model.dart';

enum PaymentMode { cash, upi, bankTransfer, cheque }

extension PaymentModeLabel on PaymentMode {
  String get label {
    switch (this) {
      case PaymentMode.cash:
        return 'Cash';
      case PaymentMode.upi:
        return 'UPI';
      case PaymentMode.bankTransfer:
        return 'Bank Transfer';
      case PaymentMode.cheque:
        return 'Cheque';
    }
  }
}

/// Payment collection recorded by the sales representative.
class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.receiptNumber,
    required this.customer,
    required this.amount,
    required this.mode,
    required this.collectedAt,
    this.orderId,
    this.invoiceId,
    this.reference = '',
    this.depositTo = 'Cash in Hand',
    this.proofName = '',
    this.notes = '',
  });

  final String id;
  final String receiptNumber;
  final CustomerModel customer;
  final double amount;
  final PaymentMode mode;
  final DateTime collectedAt;
  final String? orderId;
  final String? invoiceId;
  final String reference;
  final String depositTo;
  final String proofName;
  final String notes;
}
