import 'customer_model.dart';

enum PaymentMode { bankTransfer, cash, cheque, upi, neftRtgs }

extension PaymentModeLabel on PaymentMode {
  String get label {
    switch (this) {
      case PaymentMode.bankTransfer:
        return 'Bank Transfer';
      case PaymentMode.cash:
        return 'Cash';
      case PaymentMode.cheque:
        return 'Cheque';
      case PaymentMode.upi:
        return 'UPI';
      case PaymentMode.neftRtgs:
        return 'NEFT/RTGS';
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
    this.appliedAmount,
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
  final double? appliedAmount;
  final String reference;
  final String depositTo;
  final String proofName;
  final String notes;

  double get effectiveAppliedAmount => appliedAmount ?? amount;

  PaymentModel copyWith({
    double? amount,
    PaymentMode? mode,
    DateTime? collectedAt,
    double? appliedAmount,
    String? reference,
    String? depositTo,
    String? proofName,
    String? notes,
  }) {
    return PaymentModel(
      id: id,
      receiptNumber: receiptNumber,
      customer: customer,
      amount: amount ?? this.amount,
      mode: mode ?? this.mode,
      collectedAt: collectedAt ?? this.collectedAt,
      orderId: orderId,
      invoiceId: invoiceId,
      appliedAmount: appliedAmount ?? this.appliedAmount,
      reference: reference ?? this.reference,
      depositTo: depositTo ?? this.depositTo,
      proofName: proofName ?? this.proofName,
      notes: notes ?? this.notes,
    );
  }
}
