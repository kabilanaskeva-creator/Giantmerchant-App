        import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/invoice_model.dart';
import '../../../models/payment_model.dart';
import '../../../services/sales_data_service.dart';
import 'record_payment_form.dart';

/// Modal dialog matching "Edit Payment RP-XXXXX" for updating recorded payment
/// details and the applied amount on the associated invoice.
class EditPaymentDialog extends StatefulWidget {
  const EditPaymentDialog({
    super.key,
    required this.payment,
    required this.invoice,
    required this.canApplyUpTo,
  });

  final PaymentModel payment;
  final InvoiceModel invoice;
  final double canApplyUpTo;

  static Future<bool> show(
    BuildContext context, {
    required PaymentModel payment,
    required InvoiceModel invoice,
    required double canApplyUpTo,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => EditPaymentDialog(
        payment: payment,
        invoice: invoice,
        canApplyUpTo: canApplyUpTo,
      ),
    );
    return result ?? false;
  }

  @override
  State<EditPaymentDialog> createState() => _EditPaymentDialogState();
}

class _EditPaymentDialogState extends State<EditPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _applyNowController;
  late final TextEditingController _referenceController;
  late final TextEditingController _notesController;

  late DateTime _paymentDate;
  late PaymentMode _mode;
  late String _depositTo;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    final initialAmount = widget.payment.amount;
    final initialApplied = widget.payment.effectiveAppliedAmount;
    _amountController =
        TextEditingController(text: initialAmount.toStringAsFixed(2));
    _applyNowController =
        TextEditingController(text: initialApplied.toStringAsFixed(2));
    _referenceController =
        TextEditingController(text: widget.payment.reference);
    _notesController = TextEditingController(text: widget.payment.notes);
    _paymentDate = widget.payment.collectedAt;
    _mode = widget.payment.mode;
    _depositTo =
        RecordPaymentForm.depositAccounts.contains(widget.payment.depositTo)
            ? widget.payment.depositTo
            : RecordPaymentForm.defaultDepositForMode(_mode);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _applyNowController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double get _parsedAmount =>
      double.tryParse(_amountController.text.trim()) ?? 0.0;

  double get _parsedApplyNow =>
      double.tryParse(_applyNowController.text.trim()) ?? 0.0;

  void _onAmountChanged(String value) {
    if (_syncing) return;
    _syncing = true;
    final parsed = double.tryParse(value.trim());
    if (parsed != null && parsed >= 0) {
      final nextApply = math.min(parsed, widget.canApplyUpTo);
      _applyNowController.text = nextApply.toStringAsFixed(2);
    }
    _syncing = false;
    setState(() {});
  }

  void _onApplyNowChanged(String value) {
    if (_syncing) return;
    _syncing = true;
    final parsed = double.tryParse(value.trim());
    if (parsed != null && parsed > _parsedAmount) {
      _amountController.text = parsed.toStringAsFixed(2);
    }
    _syncing = false;
    setState(() {});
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

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amountReceived = double.parse(_amountController.text.trim());
    final applyNow = double.parse(_applyNowController.text.trim());

    final service = SalesScope.of(context);
    service.updatePayment(
      widget.payment.copyWith(
        amount: amountReceived,
        appliedAmount: applyNow,
        mode: _mode,
        depositTo: _depositTo,
        reference: _referenceController.text.trim(),
        notes: _notesController.text.trim(),
        collectedAt: _paymentDate,
      ),
    );

    Navigator.of(context).pop(true);
    AppFeedback.showMessage(
      context,
      '${widget.payment.receiptNumber} updated (${AppFormatters.formatCurrency(applyNow)} applied).',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final applied = _parsedApplyNow.clamp(0.0, _parsedAmount);
    final excess = math.max(0.0, _parsedAmount - applied);

    return Dialog(
      backgroundColor: AppColors.colorBgContainer,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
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
                        'Edit Payment ${widget.payment.receiptNumber}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.brandGoldBorder),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Close',
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.colorTextSecondary,
                        ),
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
                    border: Border.all(color: AppColors.colorSplit),
                  ),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextSecondary,
                          ),
                          children: [
                            const TextSpan(text: 'Customer: '),
                            TextSpan(
                              text: widget.payment.customer.shopName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorTextHeading,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextSecondary,
                          ),
                          children: [
                            const TextSpan(text: 'Recorded amount: '),
                            TextSpan(
                              text: AppFormatters.formatCurrency(
                                widget.payment.amount,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorTextHeading,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' on ${AppFormatters.formatSlashDate(widget.payment.collectedAt)}',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCol = constraints.maxWidth >= 420;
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
                          _buildNotesField(),
                        ],
                      );
                    }
                    return Column(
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
                            Expanded(child: _buildNotesField()),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _buildInvoiceAllocationTable(),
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
                    border: Border.all(color: AppColors.colorSplit),
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextSecondary,
                          ),
                          children: [
                            const TextSpan(text: 'Applied: '),
                            TextSpan(
                              text: AppFormatters.formatCurrency(applied),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorTextHeading,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextSecondary,
                          ),
                          children: [
                            const TextSpan(text: 'Excess (unused): '),
                            TextSpan(
                              text: AppFormatters.formatCurrency(excess),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.colorTextHeading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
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
                      key: const Key('edit_payment_save_btn'),
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandGold,
                        foregroundColor: AppColors.colorText,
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
                        'Save changes',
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

  InputDecoration _boxDecoration({String? hintText}) {
    return InputDecoration(
      isDense: true,
      hintText: hintText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.colorBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        borderSide: const BorderSide(color: AppColors.colorBorder),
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
          key: const Key('edit_payment_amount_field'),
          controller: _amountController,
          onChanged: _onAmountChanged,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 13.5),
          validator: (val) {
            final parsed = double.tryParse((val ?? '').trim());
            if (parsed == null || parsed <= 0) {
              return 'Enter > 0';
            }
            return null;
          },
          decoration: _boxDecoration().copyWith(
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
            decoration: _boxDecoration(),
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
          decoration: _boxDecoration(),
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
                _depositTo = RecordPaymentForm.defaultDepositForMode(val);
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
          key: ValueKey(_depositTo),
          initialValue: _depositTo,
          isExpanded: true,
          decoration: _boxDecoration(),
          items: RecordPaymentForm.depositAccounts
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
          decoration: _boxDecoration(hintText: 'UTR / cheque no.'),
        ),
      ],
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          style: const TextStyle(fontSize: 13.5),
          decoration: _boxDecoration(),
        ),
      ],
    );
  }

  Widget _buildInvoiceAllocationTable() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.colorSplit),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Column(
          children: [
            Container(
              color: AppColors.brandGoldSurface,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: const Row(
                children: [
                  Expanded(
                    flex: 22,
                    child: Text(
                      'INVOICE#',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandForestGreen,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 17,
                    child: Text(
                      'WAS',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandForestGreen,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 22,
                    child: Text(
                      'CAN APPLY UP TO',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandForestGreen,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 24,
                    child: Text(
                      'APPLY NOW',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandForestGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.brandGold),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    flex: 22,
                    child: Text(
                      widget.invoice.invoiceNumber,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 17,
                    child: Text(
                      AppFormatters.formatCurrency(
                        widget.payment.effectiveAppliedAmount,
                      ),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.colorTextBody,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 22,
                    child: Text(
                      AppFormatters.formatCurrency(widget.canApplyUpTo),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.colorTextBody,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 24,
                    child: TextFormField(
                      key: const Key('edit_payment_apply_now_field'),
                      controller: _applyNowController,
                      onChanged: _onApplyNowChanged,
                      textAlign: TextAlign.right,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 12.5),
                      validator: (val) {
                        final parsed = double.tryParse((val ?? '').trim());
                        if (parsed == null || parsed <= 0) {
                          return '> 0';
                        }
                        if (parsed > widget.canApplyUpTo + 0.01) {
                          return 'Max ${widget.canApplyUpTo.toStringAsFixed(0)}';
                        }
                        if (parsed > _parsedAmount + 0.01) {
                          return '≤ Amt';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
