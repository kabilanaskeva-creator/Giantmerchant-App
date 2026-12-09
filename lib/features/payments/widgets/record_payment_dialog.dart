import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/invoice_model.dart';
import '../../../models/payment_model.dart';
import '../../../services/sales_data_service.dart';
import 'record_payment_form.dart';

/// Modal dialog matching "Record Payment for INV-XXXXX" with partial payment
/// support, payment date, mode, deposit account, reference, proof, and notes.
class RecordPaymentDialog extends StatefulWidget {
  const RecordPaymentDialog({
    super.key,
    required this.invoice,
    required this.outstandingBalance,
  });

  final InvoiceModel invoice;
  final double outstandingBalance;

  static Future<bool> show(
    BuildContext context, {
    required InvoiceModel invoice,
    required double outstandingBalance,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => RecordPaymentDialog(
        invoice: invoice,
        outstandingBalance: outstandingBalance,
      ),
    );
    return result ?? false;
  }

  @override
  State<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _paymentDate = DateTime.now();
  PaymentMode _mode = PaymentMode.cash;
  String _depositTo = 'CASH PAYMENT';
  String _proofName = '';

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.outstandingBalance.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() => _paymentDate = picked);
    }
  }

  void _toggleMockProof() {
    setState(() {
      if (_proofName.isEmpty) {
        _proofName =
            'proof_${widget.invoice.invoiceNumber.toLowerCase()}.jpg';
      } else {
        _proofName = '';
      }
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountController.text.trim());
    final service = SalesScope.of(context);
    final receipt = service.recordPayment(
      customer: widget.invoice.customer,
      amount: amount,
      mode: _mode,
      orderId: widget.invoice.orderId,
      invoiceId: widget.invoice.id,
      reference: _referenceController.text,
      depositTo: _depositTo,
      proofName: _proofName,
      notes: _notesController.text,
      collectedAt: _paymentDate,
    );
    Navigator.of(context).pop(true);
    AppFeedback.showMessage(
      context,
      '${AppFormatters.formatCurrency(receipt.amount)} recorded for ${widget.invoice.invoiceNumber} (${receipt.receiptNumber}).',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Record Payment for ${widget.invoice.invoiceNumber}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Close',
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.colorTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              RecordPaymentForm(
                formKey: _formKey,
                amountController: _amountController,
                referenceController: _referenceController,
                notesController: _notesController,
                outstandingBalance: widget.outstandingBalance,
                enforceMaxOutstanding: true,
                paymentDate: _paymentDate,
                mode: _mode,
                depositTo: _depositTo,
                proofName: _proofName,
                onPickDate: _pickDate,
                onModeChanged: (val) => setState(() {
                  _mode = val;
                  _depositTo = RecordPaymentForm.defaultDepositForMode(val);
                }),
                onDepositChanged: (val) => setState(() => _depositTo = val),
                onToggleProof: _toggleMockProof,
                onCancel: () => Navigator.of(context).pop(false),
                onSave: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
