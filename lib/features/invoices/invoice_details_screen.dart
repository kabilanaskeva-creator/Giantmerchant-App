import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../models/invoice_model.dart';
import '../../models/payment_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../payments/widgets/edit_payment_dialog.dart';
import '../payments/widgets/record_payment_dialog.dart';

/// Invoice details page opened when tapping an invoice row:
/// - Red Outstanding banner card with `Record Payment` button
/// - Segmented `Tax invoice` | `Summary` tabs
/// - Full printable GST Tax Invoice sheet (with Overdue / Paid ribbon, e-Invoice QR,
///   UPI QR, Balance Due) and structured Summary view (`Status: SENT`, Customer,
///   Date, Beat, Sent, Products, Sub Total, GST, Round Off, Total).
class InvoiceDetailsScreen extends StatefulWidget {
  const InvoiceDetailsScreen({
    super.key,
    required this.invoiceId,
  });

  final String invoiceId;

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  int _selectedTab = 0; // 0 = Tax invoice, 1 = Summary

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final idx =
        service.invoices.indexWhere((inv) => inv.id == widget.invoiceId);
    if (idx == -1) {
      return const Scaffold(
        backgroundColor: AppColors.colorBgLayout,
        appBar: GiantMerchantsAppBar(
          title: 'Invoice Details',
          showLogo: false,
        ),
        body: Center(child: Text('Invoice not found')),
      );
    }

    final invoice = service.invoices[idx];
    final recordedPayments = service.paymentsForInvoice(invoice.id);
    final paidAmount = service.paidAmountForInvoice(invoice.id);
    final outstanding = service.outstandingForInvoice(invoice);
    final isPending = outstanding > 0.01;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        title: invoice.invoiceNumber,
        showLogo: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPending)
              Container(
                key: const Key('invoice_outstanding_banner'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.colorErrorBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.colorErrorBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Outstanding',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.colorTextTertiary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppFormatters.formatCurrency(outstanding),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.colorError,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      key: const Key('invoice_detail_record_payment_btn'),
                      onPressed: () {
                        RecordPaymentDialog.show(
                          context,
                          invoice: invoice,
                          outstandingBalance: outstanding,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.colorError,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.monetization_on_outlined, size: 17),
                      label: const Text(
                        'Record Payment',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.colorSuccessBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.colorSuccessBorder),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payment Status',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.colorTextTertiary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Paid in full',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.colorSuccess,
                          ),
                        ),
                      ],
                    ),
                    AntTag(label: 'Paid', tone: AntTagTone.success),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            _InvoiceTabToggle(
              selectedTab: _selectedTab,
              onSelect: (tab) => setState(() => _selectedTab = tab),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_selectedTab == 0)
              _TaxInvoiceSheetCard(
                invoice: invoice,
                paidAmount: paidAmount,
                balanceDue: outstanding,
                salesPersonName: service.currentEmployee.name,
                salesPersonPhone: service.currentEmployee.phone,
              )
            else
              _InvoiceSummaryView(invoice: invoice),
            if (recordedPayments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              _PaymentsRecordedCard(
                payments: recordedPayments,
                salesPersonName: service.currentEmployee.name,
                onEditPayment: (payment) {
                  final otherPaid = paidAmount - payment.effectiveAppliedAmount;
                  final canApplyUpTo =
                      (invoice.amount - otherPaid).clamp(0.0, invoice.amount);
                  EditPaymentDialog.show(
                    context,
                    payment: payment,
                    invoice: invoice,
                    canApplyUpTo: canApplyUpTo,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InvoiceTabToggle extends StatelessWidget {
  const _InvoiceTabToggle({
    required this.selectedTab,
    required this.onSelect,
  });

  final int selectedTab;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.colorBgLayout,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.colorBorderSecondary),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: 'Tax invoice',
              selected: selectedTab == 0,
              onTap: () => onSelect(0),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: 'Summary',
              selected: selectedTab == 1,
              onTap: () => onSelect(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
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
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: selected ? Border.all(color: AppColors.colorBorder) : null,
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected
                ? AppColors.colorTextHeading
                : AppColors.colorTextSecondary,
          ),
        ),
      ),
    );
  }
}

class _TaxInvoiceSheetCard extends StatelessWidget {
  const _TaxInvoiceSheetCard({
    required this.invoice,
    required this.paidAmount,
    required this.balanceDue,
    required this.salesPersonName,
    required this.salesPersonPhone,
  });

  final InvoiceModel invoice;
  final double paidAmount;
  final double balanceDue;
  final String salesPersonName;
  final String salesPersonPhone;

  @override
  Widget build(BuildContext context) {
    final isPending = balanceDue > 0.01;
    final halfGstPercent = (invoice.gstRatePercent / 2).toStringAsFixed(
      invoice.gstRatePercent % 2 == 0 ? 0 : 1,
    );
    final cgst = invoice.totalGstAmount / 2;
    final sgst = invoice.totalGstAmount / 2;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.colorBorderSecondary),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF9CA3AF)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.brandForestGreen,
                                width: 1.5,
                              ),
                            ),
                            child: const Text(
                              'GM',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: AppColors.brandForestGreen,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'GIANT MERCHANTS',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandForestGreen,
                                  ),
                                ),
                                Text(
                                  'NO 89,90, THIRD CROSS STREET VENKATESWARA COLONY\nKOTIVAKKAM, CHENNAI - 600041\nGSTIN: 33ABBFF4133G1ZW\nMSME: UDYAM-TN-02-0411066 / FSSAI No: 20240618106130394\n8807699428, 8778500053, 9500061066 / giantfmcgmerchants@gmail.com',
                                  style: TextStyle(
                                    fontSize: 7.5,
                                    height: 1.35,
                                    color: AppColors.colorTextBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'TAX INVOICE',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandForestGreen,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Invoice# ${invoice.invoiceNumber}',
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.colorTextHeading,
                                ),
                              ),
                              Text(
                                'Order# ${invoice.orderNumber}',
                                style: const TextStyle(
                                  fontSize: 8,
                                  color: AppColors.colorTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFF9CA3AF)),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _metaRow(
                                    'Invoice Date',
                                    AppFormatters.formatSlashDate(
                                      invoice.issuedAt,
                                    ),
                                  ),
                                  _metaRow(
                                    'Payment Terms',
                                    'DUE ON RECEIPT',
                                  ),
                                  _metaRow(
                                    'Due Date',
                                    AppFormatters.formatSlashDate(
                                      invoice.issuedAt,
                                    ),
                                  ),
                                  _metaRow(
                                    'Sales person',
                                    '$salesPersonName $salesPersonPhone',
                                  ),
                                  _metaRow('BEAT OF', invoice.customer.beat),
                                ],
                              ),
                            ),
                          ),
                          Container(width: 1, color: const Color(0xFF9CA3AF)),
                          Expanded(
                            flex: 4,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Bill To :',
                                    style: TextStyle(
                                      fontSize: 8,
                                      color: AppColors.colorTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    invoice.customer.shopName.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1D4ED8),
                                    ),
                                  ),
                                  Text(
                                    [
                                      if (invoice.customer.address.isNotEmpty)
                                        invoice.customer.address,
                                      if (invoice.customer.city.isNotEmpty)
                                        invoice.customer.city,
                                    ].join(', '),
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: AppColors.colorTextBody,
                                    ),
                                  ),
                                  Text(
                                    invoice.customer.phone,
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: AppColors.colorTextBody,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(width: 1, color: const Color(0xFF9CA3AF)),
                          const Expanded(
                            flex: 2,
                            child: Padding(
                              padding: EdgeInsets.all(6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ship To :',
                                    style: TextStyle(
                                      fontSize: 8,
                                      color: AppColors.colorTextSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text('-', style: TextStyle(fontSize: 8)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFF9CA3AF)),
                    Table(
                      border: TableBorder.symmetric(
                        inside: const BorderSide(
                          color: Color(0xFFD1D5DB),
                          width: 0.7,
                        ),
                      ),
                      columnWidths: const {
                        0: FixedColumnWidth(20),
                        1: FlexColumnWidth(2.4),
                        2: FlexColumnWidth(1.0),
                        3: FlexColumnWidth(1.2),
                        4: FlexColumnWidth(0.7),
                        5: FlexColumnWidth(0.9),
                        6: FlexColumnWidth(1.1),
                        7: FlexColumnWidth(1.2),
                      },
                      children: [
                        const TableRow(
                          decoration: BoxDecoration(color: Color(0xFFF3F4F6)),
                          children: [
                            _SheetCell('#', header: true),
                            _SheetCell('Item', header: true),
                            _SheetCell('MRP', header: true),
                            _SheetCell('HSN/SAC', header: true),
                            _SheetCell('Qty', header: true),
                            _SheetCell('Units', header: true),
                            _SheetCell('Rate', header: true),
                            _SheetCell('Amount', header: true, alignRight: true),
                          ],
                        ),
                        if (invoice.items.isEmpty)
                          TableRow(
                            children: [
                              const _SheetCell('1'),
                              _SheetCell('Order ${invoice.orderNumber}'),
                              const _SheetCell('—'),
                              const _SheetCell('19053100'),
                              const _SheetCell('1'),
                              const _SheetCell('box'),
                              _SheetCell(
                                invoice.subtotalAmount.toStringAsFixed(2),
                              ),
                              _SheetCell(
                                invoice.subtotalAmount.toStringAsFixed(2),
                                alignRight: true,
                              ),
                            ],
                          )
                        else
                          ...invoice.items.asMap().entries.map((entry) {
                            final idx = entry.key + 1;
                            final item = entry.value;
                            return TableRow(
                              children: [
                                _SheetCell('$idx'),
                                _SheetCell(item.product.name),
                                _SheetCell(
                                  item.product.mrp.toStringAsFixed(2),
                                ),
                                const _SheetCell('19053100'),
                                _SheetCell('${item.quantity}'),
                                _SheetCell(item.product.unit),
                                _SheetCell(
                                  item.effectiveRate.toStringAsFixed(2),
                                ),
                                _SheetCell(
                                  item.lineSubtotal.toStringAsFixed(2),
                                  alignRight: true,
                                ),
                              ],
                            );
                          }),
                      ],
                    ),
                    const Divider(height: 1, color: Color(0xFF9CA3AF)),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                'Items in Total ${invoice.totalQuantity}',
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Container(width: 1, color: const Color(0xFF9CA3AF)),
                          Expanded(
                            flex: 5,
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    6,
                                    8,
                                    4,
                                  ),
                                  child: Column(
                                    children: [
                                      _totalRow(
                                        'Sub Total\n(Tax Exclusive)',
                                        invoice.subtotalAmount
                                            .toStringAsFixed(2),
                                      ),
                                      _totalRow(
                                        'Total Taxable Amount',
                                        invoice.subtotalAmount
                                            .toStringAsFixed(2),
                                      ),
                                      _totalRow(
                                        'CGST ($halfGstPercent%)',
                                        cgst.toStringAsFixed(2),
                                      ),
                                      _totalRow(
                                        'SGST ($halfGstPercent%)',
                                        sgst.toStringAsFixed(2),
                                      ),
                                      _totalRow(
                                        'Rounding',
                                        invoice.roundingAdjustment
                                            .toStringAsFixed(2),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1, color: Color(0xFFD1D5DB)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  child: Column(
                                    children: [
                                      _totalRow(
                                        'Total',
                                        AppFormatters.formatCurrency(
                                          invoice.amount,
                                        ),
                                        isBold: true,
                                      ),
                                      _totalRow(
                                        'Payment Made',
                                        '(-) ${paidAmount.toStringAsFixed(2)}',
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  color: const Color(0xFFF3F4F6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  child: _totalRow(
                                    'Balance Due',
                                    AppFormatters.formatCurrency(balanceDue),
                                    isBold: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFF9CA3AF)),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Text(
                        'Total In Words : ${_amountInWords(invoice.amount)}',
                        style: const TextStyle(
                          fontSize: 8,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFF9CA3AF)),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Table(
                                  columnWidths: const {
                                    0: FlexColumnWidth(1.45),
                                    1: FlexColumnWidth(1.3),
                                    2: FlexColumnWidth(1.05),
                                    3: FlexColumnWidth(1.2),
                                  },
                                  border: TableBorder.all(
                                    color: const Color(0xFF9CA3AF),
                                    width: 0.7,
                                  ),
                                  children: const [
                                    TableRow(
                                      decoration: BoxDecoration(
                                        color: Color(0xFFF3F4F6),
                                      ),
                                      children: [
                                        _SheetCell('Account Name', header: true),
                                        _SheetCell('Account No', header: true),
                                        _SheetCell('Bank Name', header: true),
                                        _SheetCell('IFSC code', header: true),
                                      ],
                                    ),
                                    TableRow(
                                      children: [
                                        _SheetCell(
                                          'GIANT MERCHANTS',
                                          singleLineScale: true,
                                        ),
                                        _SheetCell(
                                          '10274826042',
                                          singleLineScale: true,
                                        ),
                                        _SheetCell(
                                          'IDFC BANK',
                                          singleLineScale: true,
                                        ),
                                        _SheetCell(
                                          'IDFB0080138',
                                          singleLineScale: true,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Terms & Conditions :',
                                  style: TextStyle(
                                    fontSize: 7.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  '1. Payment: Due within 7 days from invoice date. 15% interest applies beyond credit period.\n'
                                  '2. Inspection: Verify quantity and quality before unloading. No returns except for expired goods (within 1 month of expiry).\n'
                                  '3. Tax & Jurisdiction: All goods are GST applicable. Disputes subject to Chennai jurisdiction.\n'
                                  '4. Cheque Bounce: Rs 600/- Charges as per HDFC Bank norms will apply.',
                                  style: TextStyle(
                                    fontSize: 6.8,
                                    height: 1.35,
                                    color: AppColors.colorTextBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.topCenter,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Column(
                                        children: [
                                          const Text(
                                            'E-INVOICE QR (sample)',
                                            style: TextStyle(
                                              fontSize: 6.5,
                                              color:
                                                  AppColors.colorTextSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Container(
                                            width: 48,
                                            height: 48,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: AppColors.colorBorder,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.qr_code_2_rounded,
                                              size: 42,
                                              color: AppColors.brandForestGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 6),
                                      Column(
                                        children: [
                                          const Text(
                                            'SCAN TO PAY US',
                                            style: TextStyle(
                                              fontSize: 6.5,
                                              color:
                                                  AppColors.colorTextSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Container(
                                            width: 48,
                                            height: 48,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: AppColors.colorBorder,
                                              ),
                                            ),
                                            child: const Text(
                                              'UPI QR',
                                              style: TextStyle(
                                                fontSize: 7.5,
                                                color:
                                                    AppColors.colorTextTertiary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'IRN : GM${invoice.invoiceNumber.replaceAll('-', '')}585a47e6b582c8\nAck No : 111795410938264 · Ack Date : ${AppFormatters.formatSlashDate(invoice.issuedAt)}',
                                  textAlign: TextAlign.left,
                                  style: const TextStyle(
                                    fontSize: 6.5,
                                    color: AppColors.colorTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: -28,
              child: Transform.rotate(
                angle: -0.785,
                child: Container(
                  width: 108,
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  color: isPending
                      ? AppColors.colorError
                      : AppColors.colorSuccess,
                  alignment: Alignment.center,
                  child: Text(
                    isPending ? 'Overdue' : 'Paid',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 7.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 7.2,
                color: AppColors.colorTextSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              ': $value',
              style: const TextStyle(
                fontSize: 7.2,
                fontWeight: FontWeight.w600,
                color: AppColors.colorTextHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 8.5 : 7.6,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w400,
                color: AppColors.colorTextHeading,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 8.5 : 7.6,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: AppColors.colorTextHeading,
            ),
          ),
        ],
      ),
    );
  }

  String _amountInWords(double amount) {
    final rupees = amount.round();
    if (rupees <= 0) return 'Indian Rupee Zero Only';
    return 'Indian Rupee ${_intToIndianWords(rupees)} Only';
  }

  String _intToIndianWords(int number) {
    const units = [
      '',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen',
    ];
    const tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety',
    ];
    if (number < 20) return units[number];
    if (number < 100) {
      final rem = number % 10;
      return '${tens[number ~/ 10]}${rem > 0 ? ' ${units[rem]}' : ''}';
    }
    if (number < 1000) {
      final rem = number % 100;
      return '${units[number ~/ 100]} Hundred${rem > 0 ? ' ${_intToIndianWords(rem)}' : ''}';
    }
    if (number < 100000) {
      final rem = number % 1000;
      return '${_intToIndianWords(number ~/ 1000)} Thousand${rem > 0 ? ' ${_intToIndianWords(rem)}' : ''}';
    }
    final rem = number % 100000;
    return '${_intToIndianWords(number ~/ 100000)} Lakh${rem > 0 ? ' ${_intToIndianWords(rem)}' : ''}';
  }
}

class _SheetCell extends StatelessWidget {
  const _SheetCell(
    this.text, {
    this.header = false,
    this.alignRight = false,
    this.singleLineScale = false,
  });

  final String text;
  final bool header;
  final bool alignRight;
  final bool singleLineScale;

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      text,
      textAlign: alignRight ? TextAlign.right : TextAlign.left,
      maxLines: singleLineScale ? 1 : null,
      softWrap: !singleLineScale,
      style: TextStyle(
        fontSize: 7.3,
        fontWeight: header ? FontWeight.w700 : FontWeight.w500,
        color: AppColors.colorTextHeading,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: singleLineScale
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment:
                  alignRight ? Alignment.centerRight : Alignment.centerLeft,
              child: textWidget,
            )
          : textWidget,
    );
  }
}

class _InvoiceSummaryView extends StatelessWidget {
  const _InvoiceSummaryView({required this.invoice});

  final InvoiceModel invoice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntCard(
          borderRadius: 12,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Status: ',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.colorTextTertiary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      invoice.statusLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1D4ED8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _detailLine('Customer:', invoice.customer.shopName),
              const SizedBox(height: 8),
              _detailLine(
                'Date:',
                AppFormatters.formatSlashDate(invoice.issuedAt),
              ),
              const SizedBox(height: 8),
              _detailLine('Beat:', invoice.customer.beat),
              const SizedBox(height: 8),
              _detailLine(
                'Sent:',
                '${invoice.sentBy} · ${AppFormatters.formatSlashDate(invoice.issuedAt)} ${AppFormatters.formatTime(invoice.issuedAt)}',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AntCard(
          borderRadius: 12,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Products',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.colorTextHeading,
                ),
              ),
              const Divider(height: 20, color: AppColors.colorBorderSecondary),
              if (invoice.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order ${invoice.orderNumber}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                      Text(
                        AppFormatters.formatCurrency(invoice.subtotalAmount),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...invoice.items.map((item) {
                  final gstPct = (item.product.gstRate * 100).round();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.colorTextHeading,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.quantity} × ${AppFormatters.formatCurrency(item.effectiveRate)} · GST $gstPct%',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.colorTextTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          AppFormatters.formatCurrency(item.lineSubtotal),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorTextHeading,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              const Divider(height: 14, color: AppColors.colorBorderSecondary),
              _amountRow(
                'Sub Total',
                AppFormatters.formatCurrency(invoice.subtotalAmount),
              ),
              const SizedBox(height: 8),
              _amountRow(
                'GST',
                AppFormatters.formatCurrency(invoice.totalGstAmount),
              ),
              const SizedBox(height: 8),
              _amountRow(
                'Round Off',
                AppFormatters.formatCurrency(invoice.roundingAdjustment),
              ),
              const Divider(height: 22, color: AppColors.colorBorder),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(invoice.amount),
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailLine(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.colorTextTertiary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.colorTextHeading,
            ),
          ),
        ),
      ],
    );
  }

  Widget _amountRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.colorTextTertiary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.colorTextSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PaymentsRecordedCard extends StatelessWidget {
  const _PaymentsRecordedCard({
    required this.payments,
    required this.salesPersonName,
    required this.onEditPayment,
  });

  final List<PaymentModel> payments;
  final String salesPersonName;
  final ValueChanged<PaymentModel> onEditPayment;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      key: const Key('payments_recorded_card'),
      borderRadius: 12,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payments recorded',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.colorTextHeading,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.colorSplit),
          for (int i = 0; i < payments.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.colorSplit),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${payments[i].receiptNumber} · ${payments[i].mode.label}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.colorTextHeading,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${AppFormatters.formatSlashDate(payments[i].collectedAt)} · $salesPersonName',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.colorTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(
                      payments[i].effectiveAppliedAmount,
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    key: Key('edit_recorded_payment_${payments[i].id}'),
                    onPressed: () => onEditPayment(payments[i]),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.brandGoldDeep,
                      backgroundColor: AppColors.brandGoldSurface,
                      side: const BorderSide(color: AppColors.brandGoldBorder),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
