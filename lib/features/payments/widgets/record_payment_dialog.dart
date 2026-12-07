import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/invoice_model.dart';
import '../../../models/payment_model.dart';
import '../../../services/sales_data_service.dart';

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
  static const List<String> _depositAccounts = [
    'CASH PAYMENT',
    'HDFC BANK',
    'IDFC BANK',
    'UPI SETTLEMENT',
  ];

  final _formKey = GlobalKey<FormState>();
  final _depositFieldKey = GlobalKey<FormFieldState<String>>();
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
    final dueText = AppFormatters.formatCurrency(widget.outstandingBalance);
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
          child: Form(
            key: _formKey,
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
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.colorBgLayout,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.colorBorderSecondary),
                  ),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.colorTextBody,
                      ),
                      children: [
                        const TextSpan(text: 'Balance due: '),
                        TextSpan(
                          text: dueText,
                          style: const TextStyle(
                            color: AppColors.colorError,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCol = constraints.maxWidth >= 340;
                    if (!twoCol) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAmountField(),
                          const SizedBox(height: 12),
                          _buildDateField(),
                          const SizedBox(height: 12),
                          _buildModeDropdown(),
                          const SizedBox(height: 12),
                          _buildDepositDropdown(),
                          const SizedBox(height: 12),
                          _buildReferenceField(),
                          const SizedBox(height: 12),
                          _buildProofField(),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildAmountField()),
                            const SizedBox(width: 12),
                            Expanded(child: _buildDateField()),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildModeDropdown()),
                            const SizedBox(width: 12),
                            Expanded(child: _buildDepositDropdown()),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildReferenceField()),
                            const SizedBox(width: 12),
                            Expanded(child: _buildProofField()),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Notes',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.colorTextBody,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Optional payment notes...',
                    contentPadding: const EdgeInsets.all(10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.colorBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: AppColors.colorBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.colorTextHeading,
                        side: const BorderSide(color: AppColors.colorBorder),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandForestGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _requiredLabel(String text) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: AppColors.colorTextBody,
        ),
        children: [
          const TextSpan(
            text: '* ',
            style: TextStyle(color: AppColors.colorError),
          ),
          TextSpan(text: text),
        ],
      ),
    );
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Amount Received'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 13.5),
          validator: (val) {
            final parsed = double.tryParse((val ?? '').trim());
            if (parsed == null || parsed <= 0) {
              return 'Enter > 0';
            }
            if (parsed > widget.outstandingBalance + 0.01) {
              return 'Max ${widget.outstandingBalance.toStringAsFixed(2)}';
            }
            return null;
          },
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.colorBgLayout,
                border: Border(
                  right: BorderSide(color: AppColors.colorBorder),
                ),
              ),
              child: const Text(
                'INR',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.colorTextSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Enter less than the balance for a partial payment.',
          style: TextStyle(
            fontSize: 11,
            color: AppColors.colorTextTertiary,
            height: 1.25,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Payment Date'),
        const SizedBox(height: 6),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(color: AppColors.colorBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(color: AppColors.colorBorder),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppFormatters.formatSlashDate(_paymentDate),
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.colorTextTertiary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Payment Mode'),
        const SizedBox(height: 6),
        DropdownButtonFormField<PaymentMode>(
          initialValue: _mode,
          isExpanded: true,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
          ),
          items: PaymentMode.values
              .map(
                (m) => DropdownMenuItem<PaymentMode>(
                  value: m,
                  child: Text(m.label, style: const TextStyle(fontSize: 13.5)),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _mode = val;
                if (val == PaymentMode.cash) {
                  _depositTo = 'CASH PAYMENT';
                } else if (val == PaymentMode.upi) {
                  _depositTo = 'UPI SETTLEMENT';
                } else {
                  _depositTo = 'IDFC BANK';
                }
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildDepositDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Deposit To'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: _depositFieldKey,
          initialValue: _depositTo,
          isExpanded: true,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
          ),
          items: _depositAccounts
              .map(
                (acc) => DropdownMenuItem<String>(
                  value: acc,
                  child: Text(
                    acc,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5),
                  ),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _depositTo = val);
          },
        ),
      ],
    );
  }

  Widget _buildReferenceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reference#',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.colorTextBody,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _referenceController,
          style: const TextStyle(fontSize: 13.5),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'UTR / cheque no.',
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: const BorderSide(color: AppColors.colorBorder),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProofField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment proof',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.colorTextBody,
          ),
        ),
        const SizedBox(height: 6),
        if (_proofName.isEmpty)
          OutlinedButton.icon(
            onPressed: _toggleMockProof,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.colorTextHeading,
              side: const BorderSide(color: AppColors.colorBorder),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            icon: const Icon(Icons.upload_rounded, size: 16),
            label: const Text('Upload', style: TextStyle(fontSize: 13)),
          )
        else
          InkWell(
            onTap: _toggleMockProof,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.colorSuccessBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.colorSuccessBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 15,
                    color: AppColors.colorSuccess,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _proofName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.colorSuccess,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.colorTextSecondary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
