import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../core/utils/formatters.dart';
import '../../models/customer_model.dart';
import '../../models/order_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../customers/customer_detail_screen.dart';

/// Order details screen showing dark summary hero card, 3-step delivery progress,
/// printable "Sales order" sheet, and clean itemized "Summary" tab.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.orderId,
    this.openCustomerOnBack = false,
  });

  final String orderId;
  final bool openCustomerOnBack;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  int _selectedTab = 0; // 0 = Sales order, 1 = Summary

  void _handleBack(BuildContext context, CustomerModel customer) {
    if (widget.openCustomerOnBack) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => CustomerDetailScreen(
            customerId: customer.id,
            initialTab: 1,
          ),
        ),
      );
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _openCustomerDetails(BuildContext context, CustomerModel customer) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerDetailScreen(customerId: customer.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final orderIndex = service.orders.indexWhere((o) => o.id == widget.orderId);
    if (orderIndex == -1) {
      return Scaffold(
        backgroundColor: AppColors.colorBgLayout,
        appBar: const GiantMerchantsAppBar(
          title: 'Order Details',
          showLogo: false,
        ),
        body: const Center(child: Text('Order not found')),
      );
    }
    final order = service.orders[orderIndex];
    final itemCount = order.items.length;

    return PopScope(
      canPop: !widget.openCustomerOnBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.openCustomerOnBack) {
          _handleBack(context, order.customer);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.colorBgLayout,
        appBar: GiantMerchantsAppBar(
          title: order.orderNumber,
          showLogo: false,
          onBackTap: () => _handleBack(context, order.customer),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _OrderHeroCard(
                order: order,
                itemCount: itemCount,
                onTap: () => _openCustomerDetails(context, order.customer),
              ),
              const SizedBox(height: AppSpacing.md),
              _OrderProgressCard(
                order: order,
                onAdvanceStatus: (nextStatus) {
                  service.updateOrderStatus(order.id, nextStatus);
                  AppFeedback.showMessage(
                    context,
                    '${order.orderNumber} marked as ${nextStatus.label}.',
                    isSuccess: true,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _OrderTabToggle(
                selectedTab: _selectedTab,
                onSelect: (tab) => setState(() => _selectedTab = tab),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_selectedTab == 0)
                _SalesOrderSheetCard(
                  order: order,
                  salesPersonName: service.currentEmployee.name,
                  salesPersonPhone: service.currentEmployee.phone,
                )
              else
                _OrderSummaryTabCard(order: order),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderHeroCard extends StatelessWidget {
  const _OrderHeroCard({
    required this.order,
    required this.itemCount,
    required this.onTap,
  });

  final OrderModel order;
  final int itemCount;
  final VoidCallback onTap;

  AntTagTone get _statusTone {
    switch (order.status) {
      case OrderStatus.sent:
        return AntTagTone.info;
      case OrderStatus.draft:
        return AntTagTone.neutral;
      case OrderStatus.outForDelivery:
        return AntTagTone.warning;
      case OrderStatus.invoice:
        return AntTagTone.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.brandForestGreen,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F043B29),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${order.orderNumber} · ${AppFormatters.formatSlashDate(order.createdAt)}',
                      style: const TextStyle(
                        color: AppColors.colorTextOnDarkSubtle,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: order.status == OrderStatus.sent
                          ? AppColors.brandDarkForestGreen
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: order.status == OrderStatus.sent
                        ? const Text(
                            'Sent',
                            style: TextStyle(
                              color: AppColors.brandGoldLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : AntTag(
                            label: order.status.label,
                            tone: _statusTone,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                order.customer.shopName,
                style: const TextStyle(
                  color: AppColors.brandGoldLight,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${order.customer.beat} · $itemCount item${itemCount == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: AppColors.colorTextOnDarkMuted,
                  fontSize: 13,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: AppColors.brandForestBorder),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Order total',
                    style: TextStyle(
                      color: AppColors.colorTextOnDarkMuted,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(order.totalAmount),
                    style: const TextStyle(
                      color: AppColors.brandGoldLight,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderProgressCard extends StatelessWidget {
  const _OrderProgressCard({
    required this.order,
    required this.onAdvanceStatus,
  });

  final OrderModel order;
  final ValueChanged<OrderStatus> onAdvanceStatus;

  @override
  Widget build(BuildContext context) {
    final sentDone = order.status.isPlaced;
    final deliveryDone = order.status == OrderStatus.outForDelivery ||
        order.status == OrderStatus.invoice;
    final invoicedDone = order.status == OrderStatus.invoice;

    return AntCard(
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _StepNode(
              icon: Icons.send_rounded,
              title: 'Sent',
              subtitle: sentDone
                  ? '${AppFormatters.formatSlashDate(order.createdAt)} ${AppFormatters.formatTime(order.createdAt)}'
                  : 'Draft',
              isActive: sentDone,
              onTap: order.status == OrderStatus.draft
                  ? () => onAdvanceStatus(OrderStatus.sent)
                  : null,
            ),
          ),
          _StepConnector(isHighlighted: deliveryDone),
          Expanded(
            child: _StepNode(
              icon: Icons.local_shipping_outlined,
              title: 'Out for delivery',
              subtitle: deliveryDone ? 'Dispatched' : 'Waiting',
              isActive: deliveryDone,
              onTap: order.status == OrderStatus.sent
                  ? () => onAdvanceStatus(OrderStatus.outForDelivery)
                  : null,
            ),
          ),
          _StepConnector(isHighlighted: invoicedDone),
          Expanded(
            child: _StepNode(
              icon: Icons.receipt_long_outlined,
              title: 'Invoiced',
              subtitle: invoicedDone ? 'Generated' : '—',
              isActive: invoicedDone,
              onTap: (order.status == OrderStatus.sent ||
                      order.status == OrderStatus.outForDelivery)
                  ? () => onAdvanceStatus(OrderStatus.invoice)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepConnector extends StatelessWidget {
  const _StepConnector({required this.isHighlighted});

  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 1.5,
      margin: const EdgeInsets.only(top: 22),
      color: isHighlighted ? AppColors.brandGold : AppColors.colorBorder,
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isActive,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? AppColors.brandGold : AppColors.colorBgLayout,
              border: Border.all(
                color:
                    isActive ? AppColors.brandGoldLight : AppColors.colorBorder,
                width: isActive ? 3 : 1,
              ),
            ),
            child: Icon(
              icon,
              size: 19,
              color: isActive
                  ? AppColors.brandDarkForestGreen
                  : AppColors.colorTextQuaternary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? AppColors.colorTextHeading
                  : AppColors.colorTextTertiary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.colorTextTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTabToggle extends StatelessWidget {
  const _OrderTabToggle({
    required this.selectedTab,
    required this.onSelect,
  });

  final int selectedTab;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.colorBorderSecondary),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabPill(
              label: 'Sales order',
              selected: selectedTab == 0,
              onTap: () => onSelect(0),
            ),
          ),
          Expanded(
            child: _TabPill(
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

class _TabPill extends StatelessWidget {
  const _TabPill({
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
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.brandGold : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? AppColors.brandDarkForestGreen
                : AppColors.colorTextHeading,
          ),
        ),
      ),
    );
  }
}

class _SalesOrderSheetCard extends StatelessWidget {
  const _SalesOrderSheetCard({
    required this.order,
    required this.salesPersonName,
    required this.salesPersonPhone,
  });

  final OrderModel order;
  final String salesPersonName;
  final String salesPersonPhone;

  String get _ribbonText {
    switch (order.status) {
      case OrderStatus.draft:
        return 'Draft order';
      case OrderStatus.sent:
        return 'Waiting for out for\ndelivery';
      case OrderStatus.outForDelivery:
        return 'Out for delivery';
      case OrderStatus.invoice:
        return 'Invoiced';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cgst = order.totalGstAmount / 2;
    final sgst = order.totalGstAmount / 2;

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
                    // Header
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
                                'SALES ORDER',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandForestGreen,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Order# ${order.orderNumber}',
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.colorTextHeading,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFF9CA3AF)),
                    // Order meta / Bill To / Ship To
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
                                  _sheetMetaRow(
                                    'Order Date',
                                    AppFormatters.formatSlashDate(
                                      order.createdAt,
                                    ),
                                  ),
                                  _sheetMetaRow(
                                    'Payment terms',
                                    'DUE ON RECEIPT',
                                  ),
                                  _sheetMetaRow(
                                    'Sales person',
                                    '$salesPersonName $salesPersonPhone',
                                  ),
                                  _sheetMetaRow('BEAT OF', order.customer.beat),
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
                                    'Bill To',
                                    style: TextStyle(
                                      fontSize: 8,
                                      color: AppColors.colorTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    order.customer.shopName.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1D4ED8),
                                    ),
                                  ),
                                  Text(
                                    [
                                      if (order.customer.address.isNotEmpty)
                                        order.customer.address,
                                      if (order.customer.city.isNotEmpty)
                                        order.customer.city,
                                    ].join(', '),
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: AppColors.colorTextBody,
                                    ),
                                  ),
                                  Text(
                                    order.customer.phone,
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
                                    'Ship To',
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
                    // Line items table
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
                            _TableCellText('#', header: true),
                            _TableCellText('Item', header: true),
                            _TableCellText('MRP', header: true),
                            _TableCellText('HSN/SAC', header: true),
                            _TableCellText('Qty', header: true),
                            _TableCellText('Units', header: true),
                            _TableCellText('Rate', header: true),
                            _TableCellText('Amount', header: true, alignRight: true),
                          ],
                        ),
                        ...order.items.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final item = entry.value;
                          return TableRow(
                            children: [
                              _TableCellText('$idx'),
                              _TableCellText(item.product.name),
                              _TableCellText(
                                item.product.mrp.toStringAsFixed(2),
                              ),
                              const _TableCellText('19053100'),
                              _TableCellText('${item.quantity}'),
                              _TableCellText(item.product.unit),
                              _TableCellText(
                                item.effectiveRate.toStringAsFixed(2),
                              ),
                              _TableCellText(
                                item.lineSubtotal.toStringAsFixed(2),
                                alignRight: true,
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                    const Divider(height: 1, color: Color(0xFF9CA3AF)),
                    // Totals split
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Items in Total ${order.totalQuantity}',
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(width: 1, color: const Color(0xFF9CA3AF)),
                          Expanded(
                            flex: 5,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                children: [
                                  _sheetTotalRow(
                                    'Sub Total (Tax Exclusive)',
                                    order.subtotalAmount.toStringAsFixed(2),
                                  ),
                                  _sheetTotalRow(
                                    'Total Taxable Amount',
                                    order.subtotalAmount.toStringAsFixed(2),
                                  ),
                                  _sheetTotalRow(
                                    'CGST 2.5 (2.5%)',
                                    cgst.toStringAsFixed(2),
                                  ),
                                  _sheetTotalRow(
                                    'SGST 2.5 (2.5%)',
                                    sgst.toStringAsFixed(2),
                                  ),
                                  _sheetTotalRow('Rounding', '0.00'),
                                  const Divider(height: 8),
                                  _sheetTotalRow(
                                    'Total',
                                    AppFormatters.formatCurrency(
                                      order.totalAmount,
                                    ),
                                    isBold: true,
                                  ),
                                ],
                              ),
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
                        'Total In Words : ${_amountInWords(order.totalAmount)}',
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
                            child: Table(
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
                                    _TableCellText('Account Name', header: true),
                                    _TableCellText('Account No', header: true),
                                    _TableCellText('Bank Name', header: true),
                                    _TableCellText('IFSC code', header: true),
                                  ],
                                ),
                                TableRow(
                                  children: [
                                    _TableCellText(
                                      'GIANT MERCHANTS',
                                      singleLineScale: true,
                                    ),
                                    _TableCellText(
                                      '10274826042',
                                      singleLineScale: true,
                                    ),
                                    _TableCellText(
                                      'IDFC BANK',
                                      singleLineScale: true,
                                    ),
                                    _TableCellText(
                                      'IDFB0080138',
                                      singleLineScale: true,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topCenter,
                              child: Column(
                                children: [
                                  const Text(
                                    'SCAN TO PAY US',
                                    style: TextStyle(
                                      fontSize: 7.5,
                                      color: AppColors.colorTextSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 50,
                                    height: 50,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.colorBorder,
                                      ),
                                    ),
                                    child: const Text(
                                      'UPI QR',
                                      style: TextStyle(
                                        fontSize: 8,
                                        color: AppColors.colorTextTertiary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(8, 0, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Terms & Conditions :',
                            style: TextStyle(
                              fontSize: 7.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '1. Payment: Due within 7 days from invoice date. 15% interest applies beyond credit period.\n'
                            '2. Inspection: Verify quantity and quality before unloading. No returns except for expired goods (within 1 month of expiry).\n'
                            '3. Tax & Jurisdiction: All goods are GST applicable. Disputes subject to Chennai jurisdiction.\n'
                            '4. Cheque Bounce: Rs 600/- Charges as per HDFC Bank norms will apply.',
                            style: TextStyle(
                              fontSize: 7,
                              height: 1.35,
                              color: AppColors.colorTextBody,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (order.status != OrderStatus.invoice)
              Positioned(
                top: 14,
                left: -28,
                child: Transform.rotate(
                  angle: -0.785,
                  child: Container(
                    width: 118,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    color: AppColors.brandForestGreen,
                    alignment: Alignment.center,
                    child: Text(
                      _ribbonText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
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

  Widget _sheetMetaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 58,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 7.8,
                color: AppColors.colorTextSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              ': $value',
              style: const TextStyle(
                fontSize: 7.8,
                fontWeight: FontWeight.w600,
                color: AppColors.colorTextHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheetTotalRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 9 : 7.8,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w400,
                color: AppColors.colorTextHeading,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 9 : 7.8,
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
    final words = _intToIndianWords(rupees);
    return 'Indian Rupee $words Only';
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

class _TableCellText extends StatelessWidget {
  const _TableCellText(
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

class _OrderSummaryTabCard extends StatelessWidget {
  const _OrderSummaryTabCard({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      borderRadius: 14,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...order.items.map((item) {
            final gstPercent = (item.product.gstRate * 100).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.brandGoldSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandForestGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorTextHeading,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.quantity} × ${AppFormatters.formatCurrency(item.effectiveRate)} · GST $gstPercent%',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.colorTextTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    AppFormatters.formatCurrency(item.lineSubtotal),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorTextHeading,
                    ),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 16, color: AppColors.colorBorderSecondary),
          _summaryRow(
            'Sub Total',
            AppFormatters.formatCurrency(order.subtotalAmount),
          ),
          const SizedBox(height: 8),
          _summaryRow(
            'GST',
            AppFormatters.formatCurrency(order.totalGstAmount),
          ),
          const SizedBox(height: 8),
          _summaryRow('Round Off', '₹0.00'),
          const Divider(height: 22, color: AppColors.colorBorder),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.colorTextHeading,
                ),
              ),
              Text(
                AppFormatters.formatCurrency(order.totalAmount),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.colorTextHeading,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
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
