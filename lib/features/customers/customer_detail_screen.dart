import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../core/utils/formatters.dart';
import '../../models/customer_model.dart';
import '../../models/invoice_model.dart';
import '../../models/order_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../invoices/invoice_details_screen.dart';
import '../orders/new_order_screen.dart';
import '../orders/order_details_screen.dart';
import '../payments/widgets/record_payment_dialog.dart';
import 'add_customer_screen.dart';
import 'widgets/customer_location_sheet.dart';

/// Customer Details screen showing dark shop hero card, Outstanding / Available
/// credit KPIs, GST/Address/Mobile info, Create Sales Order action, and Ordered
/// / Invoice tabs with Record Payment modal support.
class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({
    super.key,
    required this.customerId,
    this.initialTab = 0,
  });

  final String customerId;
  final int initialTab; // 0 = Ordered, 1 = Invoice

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  late int _selectedTab;
  bool _pendingInvoicesOnly = false;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  String _twoLetterInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts[0].length >= 2) {
      return parts[0].substring(0, 2).toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'GM';
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final idx =
        service.customers.indexWhere((c) => c.id == widget.customerId);
    if (idx == -1) {
      return const Scaffold(
        backgroundColor: AppColors.colorBgLayout,
        appBar: GiantMerchantsAppBar(
          title: 'Customer Details',
          showLogo: false,
        ),
        body: Center(child: Text('Customer not found')),
      );
    }

    final customer = service.customers[idx];
    final customerOrders = service.ordersForCustomer(customer.id);
    final customerInvoices = service.invoicesForCustomer(customer.id);
    final pendingCount = service.pendingInvoiceCountForCustomer(customer.id);
    final outstanding = service.invoiceOutstandingForCustomer(customer.id);
    final availableCredit = service.availableCreditForCustomer(customer.id);

    final filteredInvoices = _pendingInvoicesOnly
        ? customerInvoices
            .where((inv) => service.outstandingForInvoice(inv) > 0.01)
            .toList()
        : customerInvoices;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        title: customer.shopName,
        showLogo: false,
        actions: [
          IconButton(
            key: const Key('edit_customer_btn'),
            tooltip: 'Edit Customer',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AddCustomerScreen(existingCustomer: customer),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CustomerHeroCard(
              customer: customer,
              initials: _twoLetterInitials(customer.shopName),
              onLocationTap: customer.isAssigned
                  ? () => CustomerLocationSheet.show(
                        context,
                        customer: customer,
                      )
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _CustomerKpiMiniCard(
                    icon: Icons.account_balance_wallet_outlined,
                    iconBg: outstanding > 0.01
                        ? AppColors.colorErrorBg
                        : AppColors.colorSuccessBg,
                    iconColor: outstanding > 0.01
                        ? AppColors.colorError
                        : AppColors.colorSuccess,
                    value: AppFormatters.formatCurrency(outstanding),
                    valueColor: outstanding > 0.01
                        ? AppColors.colorError
                        : AppColors.colorSuccess,
                    label: 'Outstanding',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _CustomerKpiMiniCard(
                    icon: Icons.credit_card_outlined,
                    iconBg: AppColors.brandForestSurface,
                    iconColor: AppColors.brandForestGreen,
                    value: AppFormatters.formatCurrency(availableCredit),
                    valueColor: AppColors.brandForestGreen,
                    label: 'Available credit',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _CustomerInfoCard(
              customer: customer,
              onCopyMobile: () {
                Clipboard.setData(ClipboardData(text: customer.phone));
                AppFeedback.showMessage(
                  context,
                  'Copied ${customer.phone}',
                  isSuccess: true,
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            if (customer.hasTier)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            NewOrderScreen(initialCustomer: customer),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandForestGreen,
                    foregroundColor: AppColors.brandGoldLight,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.note_add_outlined, size: 19),
                  label: const Text(
                    'Create Sales Order',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.colorErrorBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.colorErrorBorder),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.colorError,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Orders cannot be taken yet',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.colorError,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'This customer is not in any tier – ask the office to add them.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.colorError,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            _CustomerTabBar(
              orderedCount: customerOrders.length,
              invoiceCount: customerInvoices.length,
              pendingInvoiceCount: pendingCount,
              selectedTab: _selectedTab,
              onSelect: (tab) => setState(() => _selectedTab = tab),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_selectedTab == 0)
              _OrderedTabList(
                orders: customerOrders,
                onTapOrder: (order) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => OrderDetailsScreen(orderId: order.id),
                    ),
                  );
                },
              )
            else
              _InvoicesTabSection(
                allCount: customerInvoices.length,
                pendingCount: pendingCount,
                pendingOnly: _pendingInvoicesOnly,
                onFilterChanged: (pendingOnly) =>
                    setState(() => _pendingInvoicesOnly = pendingOnly),
                invoices: filteredInvoices,
                outstandingForInvoice: service.outstandingForInvoice,
                onRecordPayment: (invoice, due) {
                  RecordPaymentDialog.show(
                    context,
                    invoice: invoice,
                    outstandingBalance: due,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomerHeroCard extends StatelessWidget {
  const _CustomerHeroCard({
    required this.customer,
    required this.initials,
    required this.onLocationTap,
  });

  final CustomerModel customer;
  final String initials;
  final VoidCallback? onLocationTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.brandForestGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.brandGold,
              shape: BoxShape.circle,
            ),
            child: Text(
              initials,
              style: const TextStyle(
                color: AppColors.brandDarkForestGreen,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.shopName,
                  style: const TextStyle(
                    color: AppColors.brandGoldLight,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13.5,
                      color: AppColors.brandGoldLight,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${customer.customerCode} · ${customer.beat}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.colorTextOnDarkMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (customer.hasTier)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandGold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      customer.tier.label,
                      style: const TextStyle(
                        color: AppColors.brandDarkForestGreen,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5C1A22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'No tier',
                      style: TextStyle(
                        color: Color(0xFFFFB4BC),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (onLocationTap != null) ...[
            const SizedBox(width: 10),
            InkWell(
              key: const Key('customer_hero_location_btn'),
              onTap: onLocationTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.brandGold,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.location_on_outlined,
                        size: 22,
                        color: AppColors.brandDarkForestGreen,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Location',
                      style: TextStyle(
                        color: AppColors.brandGoldLight,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CustomerKpiMiniCard extends StatelessWidget {
  const _CustomerKpiMiniCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.valueColor,
    required this.label,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final Color valueColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerInfoCard extends StatelessWidget {
  const _CustomerInfoCard({
    required this.customer,
    required this.onCopyMobile,
  });

  final CustomerModel customer;
  final VoidCallback onCopyMobile;

  @override
  Widget build(BuildContext context) {
    final fullAddress = [
      if (customer.address.isNotEmpty) customer.address,
      if (customer.city.isNotEmpty) customer.city,
    ].join(', ');

    return AntCard(
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          _InfoLineRow(
            icon: Icons.account_balance_outlined,
            label: 'GST',
            value: customer.gstin.isNotEmpty
                ? '${customer.gstTreatment} (${customer.gstin})'
                : customer.gstTreatment,
          ),
          const Divider(height: 1, color: AppColors.colorBorderSecondary),
          _InfoLineRow(
            icon: Icons.location_on_outlined,
            label: 'Address',
            value: fullAddress.isNotEmpty ? fullAddress : '—',
          ),
          const Divider(height: 1, color: AppColors.colorBorderSecondary),
          _InfoLineRow(
            icon: Icons.phone_outlined,
            label: 'Mobile',
            value: customer.phone,
            trailing: IconButton(
              onPressed: onCopyMobile,
              tooltip: 'Copy phone number',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.copy_rounded,
                size: 16,
                color: AppColors.brandForestGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLineRow extends StatelessWidget {
  const _InfoLineRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.brandGoldSurface,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: AppColors.brandForestGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 4),
                      trailing!,
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerTabBar extends StatelessWidget {
  const _CustomerTabBar({
    required this.orderedCount,
    required this.invoiceCount,
    required this.pendingInvoiceCount,
    required this.selectedTab,
    required this.onSelect,
  });

  final int orderedCount;
  final int invoiceCount;
  final int pendingInvoiceCount;
  final int selectedTab;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.colorBorderSecondary),
      ),
      child: Row(
        children: [
          Expanded(
            child: _CustomerTabItem(
              count: orderedCount,
              label: 'Ordered',
              selected: selectedTab == 0,
              showDot: false,
              onTap: () => onSelect(0),
            ),
          ),
          Expanded(
            child: _CustomerTabItem(
              count: invoiceCount,
              label: 'Invoice',
              selected: selectedTab == 1,
              showDot: pendingInvoiceCount > 0,
              onTap: () => onSelect(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerTabItem extends StatelessWidget {
  const _CustomerTabItem({
    required this.count,
    required this.label,
    required this.selected,
    required this.showDot,
    required this.onTap,
  });

  final int count;
  final String label;
  final bool selected;
  final bool showDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandGold : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? AppColors.brandDarkForestGreen
                        : AppColors.colorTextHeading,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.brandDarkForestGreen
                        : AppColors.colorTextTertiary,
                  ),
                ),
              ],
            ),
            if (showDot)
              Positioned(
                top: 0,
                right: 14,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.colorError,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderedTabList extends StatelessWidget {
  const _OrderedTabList({
    required this.orders,
    required this.onTapOrder,
  });

  final List<OrderModel> orders;
  final ValueChanged<OrderModel> onTapOrder;

  AntTagTone _toneForStatus(OrderStatus status) {
    switch (status) {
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

  IconData _iconForStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.sent:
        return Icons.send_outlined;
      case OrderStatus.draft:
        return Icons.edit_note_rounded;
      case OrderStatus.outForDelivery:
        return Icons.directions_car_outlined;
      case OrderStatus.invoice:
        return Icons.receipt_long_outlined;
    }
  }

  Color _iconBg(OrderStatus status) {
    switch (status) {
      case OrderStatus.sent:
        return AppColors.colorInfoBg;
      case OrderStatus.draft:
        return AppColors.colorBgLayout;
      case OrderStatus.outForDelivery:
        return AppColors.colorWarningBg;
      case OrderStatus.invoice:
        return AppColors.colorSuccessBg;
    }
  }

  Color _iconFg(OrderStatus status) {
    switch (status) {
      case OrderStatus.sent:
        return AppColors.colorInfo;
      case OrderStatus.draft:
        return AppColors.colorTextSecondary;
      case OrderStatus.outForDelivery:
        return AppColors.colorWarning;
      case OrderStatus.invoice:
        return AppColors.colorSuccess;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const AntCard(
        borderRadius: 14,
        child: AntEmptyState(description: 'No orders yet'),
      );
    }
    return Column(
      children: orders.map((order) {
        final itemCount = order.items.length;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: AntCard(
            onTap: () => onTapOrder(order),
            borderRadius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _iconBg(order.status),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _iconForStatus(order.status),
                    size: 19,
                    color: _iconFg(order.status),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.colorTextHeading,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${AppFormatters.formatSlashDate(order.createdAt)} · $itemCount item${itemCount == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.colorTextTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      AppFormatters.formatCurrency(order.totalAmount),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.colorTextHeading,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AntTag(
                      label: order.status.label,
                      tone: _toneForStatus(order.status),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _InvoicesTabSection extends StatelessWidget {
  const _InvoicesTabSection({
    required this.allCount,
    required this.pendingCount,
    required this.pendingOnly,
    required this.onFilterChanged,
    required this.invoices,
    required this.outstandingForInvoice,
    required this.onRecordPayment,
  });

  final int allCount;
  final int pendingCount;
  final bool pendingOnly;
  final ValueChanged<bool> onFilterChanged;
  final List<InvoiceModel> invoices;
  final double Function(InvoiceModel) outstandingForInvoice;
  final void Function(InvoiceModel invoice, double outstanding) onRecordPayment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'INVOICES',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: AppColors.colorTextSecondary,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.colorBgContainer,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.colorBorder),
              ),
              child: Row(
                children: [
                  _InvoiceFilterChip(
                    label: 'All $allCount',
                    selected: !pendingOnly,
                    onTap: () => onFilterChanged(false),
                  ),
                  _InvoiceFilterChip(
                    label: 'Pending $pendingCount',
                    selected: pendingOnly,
                    onTap: () => onFilterChanged(true),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (invoices.isEmpty)
          const AntCard(
            borderRadius: 14,
            padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: AntEmptyState(description: 'No e-invoiced invoices yet'),
          )
        else
          ...invoices.map((invoice) {
            final outstanding = outstandingForInvoice(invoice);
            final isPending = outstanding > 0.01;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.colorBgContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.colorBorderSecondary),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  InvoiceDetailsScreen(invoiceId: invoice.id),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isPending
                                      ? AppColors.colorErrorBg
                                      : AppColors.colorSuccessBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.description_outlined,
                                  size: 19,
                                  color: isPending
                                      ? AppColors.colorError
                                      : AppColors.colorSuccess,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      invoice.invoiceNumber,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.colorTextHeading,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${invoice.orderNumber} · ${AppFormatters.formatSlashDate(invoice.issuedAt)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.colorTextTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppFormatters.formatCurrency(
                                      invoice.amount,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.colorTextHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AntTag(
                                        label:
                                            isPending ? 'Outstanding' : 'Paid',
                                        tone: isPending
                                            ? AntTagTone.error
                                            : AntTagTone.success,
                                      ),
                                      const SizedBox(width: 6),
                                      InkWell(
                                        key: Key(
                                          'edit_invoice_${invoice.invoiceNumber}',
                                        ),
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  InvoiceDetailsScreen(
                                                invoiceId: invoice.id,
                                              ),
                                            ),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(6),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.brandGoldSurface,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: AppColors.brandGoldBorder,
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.edit_outlined,
                                                size: 12,
                                                color:
                                                    AppColors.brandForestGreen,
                                              ),
                                              SizedBox(width: 3),
                                              Text(
                                                'Edit',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors
                                                      .brandForestGreen,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isPending)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.colorErrorBg,
                            border: Border(
                              top: BorderSide(color: AppColors.colorErrorBorder),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Outstanding ${AppFormatters.formatCurrency(outstanding)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.colorError,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () =>
                                    onRecordPayment(invoice, outstanding),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandGold,
                                  foregroundColor:
                                      AppColors.brandDarkForestGreen,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  minimumSize: const Size(0, 34),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.currency_rupee_rounded,
                                  size: 14,
                                ),
                                label: const Text(
                                  'Record Payment',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _InvoiceFilterChip extends StatelessWidget {
  const _InvoiceFilterChip({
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
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandGoldSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: selected
              ? Border.all(color: AppColors.brandGoldLight)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: AppColors.colorTextHeading,
          ),
        ),
      ),
    );
  }
}
