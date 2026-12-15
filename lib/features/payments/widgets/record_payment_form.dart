import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/payment_model.dart';

/// Shared payment form matching the ERP "Record Payment" modal layout with
/// custom cream-gold dropdowns and simple Payment Mode specific sections
/// (`Cash` denomination notes/coins table, `Cheque` bank/number/date fields,
/// or standard `Reference#` for Bank Transfer / UPI / NEFT/RTGS).
class RecordPaymentForm extends StatefulWidget {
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
    'IDFC BANK - 10274826042',
    'HDFC BANK',
    'IDFC BANK',
    'UPI SETTLEMENT',
  ];

  static String defaultDepositForMode(PaymentMode mode) {
    if (mode == PaymentMode.cash) return 'CASH PAYMENT';
    if (mode == PaymentMode.upi) return 'UPI SETTLEMENT';
    return 'IDFC BANK - 10274826042';
  }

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
  State<RecordPaymentForm> createState() => _RecordPaymentFormState();
}

class _RecordPaymentFormState extends State<RecordPaymentForm> {
  static const List<int> _noteDenoms = [500, 200, 100, 50, 20, 10];
  static const List<int> _coinDenoms = [20, 10, 5, 2, 1];

  bool _showingNotesTab = true;
  late final Map<int, TextEditingController> _noteControllers = {
    for (final d in _noteDenoms) d: TextEditingController(),
  };
  late final Map<int, TextEditingController> _coinControllers = {
    for (final d in _coinDenoms) d: TextEditingController(),
  };
  final Map<int, int> _noteCounts = {for (final d in _noteDenoms) d: 0};
  final Map<int, int> _coinCounts = {for (final d in _coinDenoms) d: 0};

  // Cheque-mode fields
  DateTime? _chequeDate;
  final _chequeNumberController = TextEditingController();
  final _chequeBankController = TextEditingController();
  final _chequeFromController = TextEditingController();

  // Above-balance-due approval state
  Timer? _approvalTimer;
  bool _isSendingApproval = false;
  bool _isExcessApproved = false;
  String _lastAmountText = '';

  @override
  void initState() {
    super.initState();
    _lastAmountText = widget.amountController.text;
    widget.amountController.addListener(_onAmountChanged);
  }

  @override
  void didUpdateWidget(covariant RecordPaymentForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amountController != widget.amountController) {
      oldWidget.amountController.removeListener(_onAmountChanged);
      _lastAmountText = widget.amountController.text;
      widget.amountController.addListener(_onAmountChanged);
    }
  }

  @override
  void dispose() {
    _approvalTimer?.cancel();
    widget.amountController.removeListener(_onAmountChanged);
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    for (final c in _coinControllers.values) {
      c.dispose();
    }
    _chequeNumberController.dispose();
    _chequeBankController.dispose();
    _chequeFromController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    final current = widget.amountController.text;
    if (current == _lastAmountText) return;
    _lastAmountText = current;
    if (!mounted) return;
    setState(() {
      if (_isExcessApproved && !_isSendingApproval) {
        _isExcessApproved = false;
      }
    });
  }

  double? get _parsedAmount =>
      double.tryParse(widget.amountController.text.trim());

  bool get _exceedsBalanceDue {
    if (!widget.enforceMaxOutstanding || widget.outstandingBalance <= 0.01) {
      return false;
    }
    final val = _parsedAmount;
    return val != null && val > widget.outstandingBalance + 0.01;
  }

  bool get _requiresApproval => _exceedsBalanceDue && !_isExcessApproved;

  Widget _disableWhenRequiresApproval(Widget child) {
    if (!_requiresApproval) return child;
    return AbsorbPointer(
      child: Opacity(
        opacity: 0.45,
        child: child,
      ),
    );
  }

  void _startSendForApprove() {
    if (_isSendingApproval) return;
    if (!_requiresApproval && !(widget.formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSendingApproval = true);
    _approvalTimer?.cancel();
    _approvalTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isSendingApproval = false;
        if (_requiresApproval) {
          _isExcessApproved = true;
        }
      });
      _handleSave();
    });
  }

  int get _notesTotal => _noteCounts.entries
      .fold<int>(0, (sum, e) => sum + (e.key * e.value));

  int get _coinsTotal => _coinCounts.entries
      .fold<int>(0, (sum, e) => sum + (e.key * e.value));

  int get _cashTotal => _notesTotal + _coinsTotal;

  void _updateDenomCount(bool isNote, int denom, String raw) {
    final count = int.tryParse(raw.trim()) ?? 0;
    final clamped = count < 0 ? 0 : count;
    setState(() {
      if (isNote) {
        _noteCounts[denom] = clamped;
      } else {
        _coinCounts[denom] = clamped;
      }
      final total = _cashTotal;
      if (total > 0) {
        widget.amountController.text = total.toStringAsFixed(2);
      } else if (_notesTotal == 0 && _coinsTotal == 0) {
        widget.amountController.clear();
      }
    });
  }

  void _clearCashDenominationRow(bool isNote, int denom) {
    setState(() {
      if (isNote) {
        _noteCounts[denom] = 0;
        _noteControllers[denom]?.clear();
      } else {
        _coinCounts[denom] = 0;
        _coinControllers[denom]?.clear();
      }
      final total = _cashTotal;
      if (total > 0) {
        widget.amountController.text = total.toStringAsFixed(2);
      } else {
        widget.amountController.clear();
      }
    });
  }

  void _clearAllCashAndAmount({bool clearAmountText = true}) {
    setState(() {
      for (final d in _noteDenoms) {
        _noteCounts[d] = 0;
        _noteControllers[d]?.clear();
      }
      for (final d in _coinDenoms) {
        _coinCounts[d] = 0;
        _coinControllers[d]?.clear();
      }
      _isExcessApproved = false;
      if (clearAmountText) {
        widget.amountController.clear();
      }
    });
  }

  Future<void> _pickChequeDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _chequeDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() => _chequeDate = picked);
    }
  }

  void _handleSave() {
    if (_requiresApproval) return;
    if (!(widget.formKey.currentState?.validate() ?? false)) return;

    if (widget.mode == PaymentMode.cheque && _chequeDate != null) {
      final chequeNo = _chequeNumberController.text.trim();
      final bank = _chequeBankController.text.trim();
      final from = _chequeFromController.text.trim();
      final dateStr = AppFormatters.formatSlashDate(_chequeDate!);
      if (widget.referenceController.text.trim().isEmpty &&
          chequeNo.isNotEmpty) {
        widget.referenceController.text = chequeNo;
      }
      if (chequeNo.isNotEmpty) {
        final existingNotes = widget.notesController.text.trim();
        final chequeInfo =
            'Cheque #$chequeNo • $dateStr • $bank • From: $from';
        if (!existingNotes.contains('Cheque #$chequeNo')) {
          widget.notesController.text =
              existingNotes.isEmpty ? chequeInfo : '$chequeInfo\n$existingNotes';
        }
      }
    } else if (widget.mode == PaymentMode.cash && _cashTotal > 0) {
      final existingNotes = widget.notesController.text.trim();
      final denomInfo =
          'Cash Denomination: Notes ₹$_notesTotal · Coins ₹$_coinsTotal';
      if (!existingNotes.contains('Cash Denomination:')) {
        widget.notesController.text =
            existingNotes.isEmpty ? denomInfo : '$denomInfo\n$existingNotes';
      }
    }

    widget.onSave();
  }

  @override
  Widget build(BuildContext context) {
    final dueText = AppFormatters.formatCurrency(widget.outstandingBalance);

    return Form(
      key: widget.formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.topField != null) ...[
            widget.topField!,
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
                    if (_requiresApproval) ...[
                      const SizedBox(height: 8),
                      _buildExcessInlineAlert(dueText),
                    ],
                    const SizedBox(height: 12),
                    _disableWhenRequiresApproval(_buildDateField()),
                    const SizedBox(height: 12),
                    _disableWhenRequiresApproval(_buildModeDropdown()),
                    const SizedBox(height: 12),
                    ..._buildModeSpecificFields(twoCol: false),
                    const SizedBox(height: 12),
                    _disableWhenRequiresApproval(_buildProofField()),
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
                      Expanded(
                        child: _disableWhenRequiresApproval(_buildDateField()),
                      ),
                    ],
                  ),
                  if (_requiresApproval) ...[
                    const SizedBox(height: 8),
                    _buildExcessInlineAlert(dueText),
                  ],
                  const SizedBox(height: 12),
                  _disableWhenRequiresApproval(
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildModeDropdown()),
                        const SizedBox(width: 12),
                        Expanded(child: _buildDepositDropdown()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._buildModeSpecificFields(twoCol: true),
                  const SizedBox(height: 12),
                  _disableWhenRequiresApproval(_buildProofField()),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _disableWhenRequiresApproval(
            Column(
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
                  controller: widget.notesController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13.5),
                  decoration: _fieldDecoration(
                    hintText: 'Optional payment notes...',
                    contentPadding: const EdgeInsets.all(10),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: OutlinedButton(
                  onPressed: _isSendingApproval ? null : widget.onCancel,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    foregroundColor: AppColors.colorTextHeading,
                    side: const BorderSide(color: AppColors.colorBorder),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                flex: 2,
                child: ElevatedButton.icon(
                  key: const Key('send_for_approve_btn'),
                  onPressed: _isSendingApproval ? null : _startSendForApprove,
                  icon: _isSendingApproval
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _requiresApproval
                                ? AppColors.brandDarkForestGreen
                                : Colors.white,
                          ),
                        )
                      : Icon(
                          Icons.send_outlined,
                          size: 15,
                          color: _requiresApproval
                              ? AppColors.brandDarkForestGreen
                              : Colors.white,
                        ),
                  label: Text(
                    _isSendingApproval ? 'Sending...' : 'Send for Approve',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    backgroundColor: _requiresApproval
                        ? AppColors.brandGold
                        : AppColors.brandForestGreen,
                    disabledBackgroundColor: _requiresApproval
                        ? AppColors.brandGoldSurface
                        : AppColors.brandForestGreen.withValues(alpha: 0.7),
                    foregroundColor: _requiresApproval
                        ? AppColors.brandDarkForestGreen
                        : Colors.white,
                    disabledForegroundColor: _requiresApproval
                        ? AppColors.brandDarkForestGreen
                        : Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildModeSpecificFields({required bool twoCol}) {
    switch (widget.mode) {
      case PaymentMode.cash:
        return [
          if (!twoCol) ...[
            _disableWhenRequiresApproval(_buildDepositDropdown()),
            const SizedBox(height: 12),
          ],
          _buildCashDenominationCard(),
        ];
      case PaymentMode.cheque:
        return [
          _disableWhenRequiresApproval(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: twoCol
                  ? [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildChequeDateField()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildChequeNumberField()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildChequeBankField()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildChequeReceivedFromField()),
                        ],
                      ),
                    ]
                  : [
                      _buildChequeDateField(),
                      const SizedBox(height: 12),
                      _buildChequeNumberField(),
                      const SizedBox(height: 12),
                      _buildChequeBankField(),
                      const SizedBox(height: 12),
                      _buildChequeReceivedFromField(),
                      const SizedBox(height: 12),
                      _buildDepositDropdown(),
                    ],
            ),
          ),
        ];
      case PaymentMode.bankTransfer:
      case PaymentMode.upi:
      case PaymentMode.neftRtgs:
        return [
          _disableWhenRequiresApproval(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!twoCol) ...[
                  _buildDepositDropdown(),
                  const SizedBox(height: 12),
                ],
                _buildReferenceField(),
              ],
            ),
          ),
        ];
    }
  }

  InputDecoration _fieldDecoration({
    String? hintText,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 10,
    ),
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      isDense: true,
      hintText: hintText,
      contentPadding: contentPadding,
      prefixIcon: prefixIcon,
      prefixIconConstraints: prefixIcon != null
          ? const BoxConstraints(minWidth: 0, minHeight: 0)
          : null,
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

  Widget _buildExcessInlineAlert(String dueText) {
    return Container(
      key: const Key('payment_excess_inline_alert'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.colorErrorBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.colorErrorBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 15,
            color: AppColors.colorError,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Amount exceeds balance due ($dueText) – requires approval',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.colorError,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountField() {
    final showRedBorder = _exceedsBalanceDue && !_isExcessApproved;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Amount Received'),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('record_payment_amount_field'),
          controller: widget.amountController,
          enabled: !_isSendingApproval,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          style: TextStyle(
            fontSize: 13.5,
            color: showRedBorder ? AppColors.colorError : AppColors.colorText,
            fontWeight: showRedBorder ? FontWeight.w700 : FontWeight.w400,
          ),
          validator: (val) {
            final parsed = double.tryParse((val ?? '').trim());
            if (parsed == null || parsed <= 0) {
              return 'Enter valid amount > 0';
            }
            if (widget.enforceMaxOutstanding &&
                !_isExcessApproved &&
                parsed > widget.outstandingBalance + 0.01) {
              return 'Max ${widget.outstandingBalance.toStringAsFixed(2)}';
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
              decoration: BoxDecoration(
                color: showRedBorder
                    ? AppColors.colorErrorBg
                    : AppColors.colorBgLayout,
                border: Border(
                  right: BorderSide(
                    color: showRedBorder
                        ? AppColors.colorError
                        : AppColors.colorBorder,
                  ),
                ),
              ),
              child: Text(
                'INR',
                style: TextStyle(
                  fontSize: 12.5,
                  color: showRedBorder
                      ? AppColors.colorError
                      : AppColors.colorTextSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: widget.amountController.text.isNotEmpty &&
                    !_isSendingApproval
                ? IconButton(
                    key: const Key('clear_payment_amount_btn'),
                    tooltip: 'Clear amount',
                    onPressed: _clearAllCashAndAmount,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: showRedBorder
                          ? AppColors.colorError
                          : AppColors.colorTextTertiary,
                    ),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: BorderSide(
                color: showRedBorder
                    ? AppColors.colorError
                    : AppColors.colorBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: BorderSide(
                color: showRedBorder
                    ? AppColors.colorError
                    : AppColors.colorBorder,
                width: showRedBorder ? 1.5 : 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              borderSide: BorderSide(
                color: showRedBorder
                    ? AppColors.colorError
                    : AppColors.brandForestGreen,
                width: 1.5,
              ),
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
          onTap: widget.onPickDate,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: InputDecorator(
            decoration: _fieldDecoration(),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppFormatters.formatSlashDate(widget.paymentDate),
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
        _ErpSelectBox<PaymentMode>(
          triggerKey: const Key('payment_mode_dropdown_trigger'),
          value: widget.mode,
          items: PaymentMode.values,
          labelBuilder: (m) => m.label,
          onChanged: widget.onModeChanged,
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
        _ErpSelectBox<String>(
          triggerKey: const Key('deposit_to_dropdown_trigger'),
          value: widget.depositTo,
          items: RecordPaymentForm.depositAccounts,
          labelBuilder: (acc) => acc,
          onChanged: widget.onDepositChanged,
        ),
      ],
    );
  }

  Widget _buildCashDenominationCard() {
    final denoms = _showingNotesTab ? _noteDenoms : _coinDenoms;
    final counts = _showingNotesTab ? _noteCounts : _coinCounts;
    final activeTotal = _showingNotesTab ? _notesTotal : _coinsTotal;
    final canTapNotes = !_requiresApproval || _notesTotal > 0;
    final canTapCoins = !_requiresApproval || _coinsTotal > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Cash Denomination',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.colorTextBody,
              ),
            ),
            if (_cashTotal > 0 && !_isSendingApproval)
              InkWell(
                key: const Key('clear_cash_denoms_btn'),
                onTap: _clearAllCashAndAmount,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    'Clear',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorError,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.colorBgContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: _requiresApproval && _cashTotal > widget.outstandingBalance
                  ? AppColors.colorError
                  : AppColors.brandGoldBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Money Notes | Coins tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    AbsorbPointer(
                      absorbing: !canTapNotes,
                      child: Opacity(
                        opacity: canTapNotes ? 1.0 : 0.45,
                        child: _CashTabButton(
                          key: const Key('cash_tab_notes'),
                          label: 'Money Notes',
                          selected: _showingNotesTab,
                          onTap: () => setState(() => _showingNotesTab = true),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    AbsorbPointer(
                      absorbing: !canTapCoins,
                      child: Opacity(
                        opacity: canTapCoins ? 1.0 : 0.45,
                        child: _CashTabButton(
                          key: const Key('cash_tab_coins'),
                          label: 'Coins',
                          selected: !_showingNotesTab,
                          onTap: () => setState(() => _showingNotesTab = false),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.colorSplit),
              // Table Header
              Container(
                color: AppColors.brandGoldSurface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'DENOMINATION',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandForestGreen,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'COUNT',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandForestGreen,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'AMOUNT',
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
              // Denomination rows: filled excess rows stay editable & highlighted red;
              // unused (0-count) rows lock while in excess state.
              ...List.generate(denoms.length, (i) {
                final denom = denoms[i];
                final count = counts[denom] ?? 0;
                final rowAmount = denom * count;
                final isEvenHighlight = i.isOdd;
                final isOffendingRow = _requiresApproval && count > 0;
                final isRowLocked = _isSendingApproval ||
                    (_requiresApproval && count == 0);

                return AbsorbPointer(
                  absorbing: isRowLocked,
                  child: Opacity(
                    opacity: isRowLocked ? 0.45 : 1.0,
                    child: Container(
                      color: isOffendingRow
                          ? AppColors.colorErrorBg.withValues(alpha: 0.7)
                          : isEvenHighlight
                              ? AppColors.brandGoldSurface.withValues(alpha: 0.55)
                              : AppColors.colorBgContainer,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  '₹$denom',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isOffendingRow
                                        ? AppColors.colorError
                                        : AppColors.colorTextHeading,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: SizedBox(
                                  height: 32,
                                  child: TextField(
                                    key: Key(
                                      'denom_${_showingNotesTab ? 'note' : 'coin'}_$denom',
                                    ),
                                    controller: (_showingNotesTab
                                        ? _noteControllers
                                        : _coinControllers)[denom],
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    onChanged: (val) => _updateDenomCount(
                                      _showingNotesTab,
                                      denom,
                                      val,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isOffendingRow
                                          ? AppColors.colorError
                                          : AppColors.colorTextHeading,
                                      fontWeight: isOffendingRow
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText: '0',
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 6,
                                      ),
                                      suffixIcon: count > 0 && !_isSendingApproval
                                          ? InkWell(
                                              key: Key(
                                                'clear_denom_${_showingNotesTab ? 'note' : 'coin'}_$denom',
                                              ),
                                              onTap: () =>
                                                  _clearCashDenominationRow(
                                                _showingNotesTab,
                                                denom,
                                              ),
                                              child: Icon(
                                                Icons.close_rounded,
                                                size: 14,
                                                color: isOffendingRow
                                                    ? AppColors.colorError
                                                    : AppColors
                                                        .colorTextTertiary,
                                              ),
                                            )
                                          : null,
                                      suffixIconConstraints:
                                          const BoxConstraints(
                                        minWidth: 24,
                                        minHeight: 24,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: BorderSide(
                                          color: isOffendingRow
                                              ? AppColors.colorError
                                              : AppColors.colorBorder,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: BorderSide(
                                          color: isOffendingRow
                                              ? AppColors.colorError
                                              : AppColors.colorBorder,
                                          width: isOffendingRow ? 1.5 : 1.0,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(6),
                                        borderSide: BorderSide(
                                          color: isOffendingRow
                                              ? AppColors.colorError
                                              : AppColors.brandForestGreen,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  AppFormatters.formatCurrency(
                                    rowAmount.toDouble(),
                                  ),
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: isOffendingRow
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: isOffendingRow
                                        ? AppColors.colorError
                                        : AppColors.colorTextSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (isOffendingRow)
                            const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Text(
                                'Exceeds balance due — reduce or clear count',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.colorError,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const Divider(height: 1, color: AppColors.colorSplit),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _showingNotesTab ? 'Notes Total' : 'Coins Total',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                    Text(
                      AppFormatters.formatCurrency(activeTotal.toDouble()),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.colorBgLayout,
                  border: Border(
                    top: BorderSide(color: AppColors.colorSplit),
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppSpacing.radiusMd - 1),
                  ),
                ),
                child: Text(
                  'Notes: ${AppFormatters.formatCurrency(_notesTotal.toDouble())} · Coins: ${AppFormatters.formatCurrency(_coinsTotal.toDouble())}   Cash Total: ${AppFormatters.formatCurrency(_cashTotal.toDouble())}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.colorTextBody,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChequeDateField() {
    return FormField<DateTime?>(
      initialValue: _chequeDate,
      validator: (val) => (widget.mode == PaymentMode.cheque &&
              !_requiresApproval &&
              !_isExcessApproved &&
              _chequeDate == null)
          ? 'Please select Cheque Date'
          : null,
      builder: (fieldState) {
        final hasError = fieldState.hasError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _requiredLabel('Cheque Date'),
            const SizedBox(height: 6),
            InkWell(
              key: const Key('cheque_date_picker'),
              onTap: () async {
                await _pickChequeDate();
                fieldState.didChange(_chequeDate);
              },
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: InputDecorator(
                decoration: InputDecoration(
                  isDense: true,
                  errorText: hasError ? fieldState.errorText : null,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: BorderSide(
                      color:
                          hasError ? AppColors.colorError : AppColors.colorBorder,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: BorderSide(
                      color:
                          hasError ? AppColors.colorError : AppColors.colorBorder,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _chequeDate == null
                            ? 'Select date'
                            : AppFormatters.formatSlashDate(_chequeDate!),
                        style: TextStyle(
                          fontSize: 13.5,
                          color: _chequeDate == null
                              ? AppColors.colorTextQuaternary
                              : AppColors.colorTextHeading,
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
      },
    );
  }

  Widget _buildChequeNumberField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Cheque Number'),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('cheque_number_input'),
          controller: _chequeNumberController,
          style: const TextStyle(fontSize: 13.5),
          validator: (val) => (widget.mode == PaymentMode.cheque &&
                  !_requiresApproval &&
                  !_isExcessApproved &&
                  (val == null || val.trim().isEmpty))
              ? 'Cheque number required'
              : null,
          decoration: _fieldDecoration(hintText: 'e.g. 004512'),
        ),
      ],
    );
  }

  Widget _buildChequeBankField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Bank Name'),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('cheque_bank_input'),
          controller: _chequeBankController,
          style: const TextStyle(fontSize: 13.5),
          validator: (val) => (widget.mode == PaymentMode.cheque &&
                  !_requiresApproval &&
                  !_isExcessApproved &&
                  (val == null || val.trim().isEmpty))
              ? 'Bank name required'
              : null,
          decoration: _fieldDecoration(hintText: 'HDFC'),
        ),
      ],
    );
  }

  Widget _buildChequeReceivedFromField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _requiredLabel('Payment Received From'),
        const SizedBox(height: 6),
        TextFormField(
          key: const Key('cheque_received_from_input'),
          controller: _chequeFromController,
          style: const TextStyle(fontSize: 13.5),
          validator: (val) => (widget.mode == PaymentMode.cheque &&
                  !_requiresApproval &&
                  !_isExcessApproved &&
                  (val == null || val.trim().isEmpty))
              ? 'Sender name required'
              : null,
          decoration: _fieldDecoration(
            hintText: 'Name on the cheque / person who handed it over',
          ),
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
          controller: widget.referenceController,
          style: const TextStyle(fontSize: 13.5),
          decoration: _fieldDecoration(hintText: 'UTR / transaction ref.'),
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
        if (widget.proofName.isEmpty)
          OutlinedButton.icon(
            onPressed: widget.onToggleProof,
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
            onTap: widget.onToggleProof,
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
                      widget.proofName,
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

/// Custom ERP dropdown box with gold focus border and cream-gold selection card
/// matching the target design (replacing native grey popup menus).
class _ErpSelectBox<T> extends StatefulWidget {
  const _ErpSelectBox({
    required this.triggerKey,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  final Key triggerKey;
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  State<_ErpSelectBox<T>> createState() => _ErpSelectBoxState<T>();
}

class _ErpSelectBoxState<T> extends State<_ErpSelectBox<T>> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: widget.triggerKey,
          onTap: () => setState(() => _isOpen = !_isOpen),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: _isOpen ? AppColors.brandGold : AppColors.colorBorder,
                width: _isOpen ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.labelBuilder(widget.value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  _isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.colorTextTertiary,
                ),
              ],
            ),
          ),
        ),
        if (_isOpen) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.colorBgContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.colorBorderSecondary),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1606452F),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.items.map((item) {
                final selected = item == widget.value;
                return InkWell(
                  onTap: () {
                    setState(() => _isOpen = false);
                    widget.onChanged(item);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.brandGoldSurface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.labelBuilder(item),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w400,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _CashTabButton extends StatelessWidget {
  const _CashTabButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.brandGoldDeep : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? AppColors.colorTextHeading
                : AppColors.colorTextSecondary,
          ),
        ),
      ),
    );
  }
}
