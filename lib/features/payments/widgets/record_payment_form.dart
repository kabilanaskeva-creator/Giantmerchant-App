import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/payment_model.dart';

/// Shared payment form fields matching the ERP "Record Payment" modal layout:
/// Balance due banner, Amount Received (with INR prefix), Payment Date,
/// Payment Mode, Deposit To, Reference#, Payment proof upload, Notes, and
/// Cancel / Save actions.
class RecordPaymentForm extends StatelessWidget {
  const RecordPaymentForm({
    super.key,
    required this.formKey,
    required this.amountController,
    required this.referenceController,
    required this.notesController,
    required this.outstandingBalance,
    required this.paymentDate,
    required this.mode,
    required this.depositTo,
    required this.proofName,
    required this.onPickDate,
    required this.onModeChanged,
    required this.onDepositChanged,
    required this.onToggleProof,
    required this.onCancel,
    required this.onSave,
    this.enforceMaxOutstanding = false,
    this.topField,
  });

  static const List<String> depositAccounts = [
    'CASH PAYMENT',
    'HDFC BANK',
    'IDFC BANK',
    'UPI SETTLEMENT',
  ];

  final GlobalKey<FormState> formKey;
  final TextEditingController amountController;
  final TextEditingController referenceController;
  final TextEditingController notesController;
  final double outstandingBalance;
  final DateTime paymentDate;
  final PaymentMode mode;
  final String depositTo;
  final String proofName;
  final VoidCallback onPickDate;
  final ValueChanged<PaymentMode> onModeChanged;
  final ValueChanged<String> onDepositChanged;
  final VoidCallback onToggleProof;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final bool enforceMaxOutstanding;
  final Widget? topField;

  @override
  Widget build(BuildContext context) {
    final dueText = AppFormatters.formatCurrency(outstandingBalance);

    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (topField != null) ...[
            topField!,
            const SizedBox(height: 12),
          ],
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
            controller: notesController,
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
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.colorTextHeading,
                  side: const BorderSide(color: AppColors.colorBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandForestGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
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
    );
  }

  static String defaultDepositForMode(PaymentMode mode) {
    if (mode == PaymentMode.cash) return 'CASH PAYMENT';
    if (mode == PaymentMode.upi) return 'UPI SETTLEMENT';
    return 'IDFC BANK';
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
          key: const Key('record_payment_amount_field'),
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 13.5),
          validator: (val) {
            final parsed = double.tryParse((val ?? '').trim());
            if (parsed == null || parsed <= 0) {
              return 'Enter > 0';
            }
            if (enforceMaxOutstanding && parsed > outstandingBalance + 0.01) {
              return 'Max ${outstandingBalance.toStringAsFixed(2)}';
            }
            return null;
          },
          decoration: InputDecoration(
            isDense: true,
            hintText: '0.00',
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
          onTap: onPickDate,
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
                    AppFormatters.formatSlashDate(paymentDate),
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
          initialValue: mode,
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
            if (val != null) onModeChanged(val);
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
          key: ValueKey(depositTo),
          initialValue: depositTo,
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
          items: depositAccounts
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
            if (val != null) onDepositChanged(val);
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
          controller: referenceController,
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
        if (proofName.isEmpty)
          OutlinedButton.icon(
            onPressed: onToggleProof,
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
            onTap: onToggleProof,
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
                      proofName,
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
