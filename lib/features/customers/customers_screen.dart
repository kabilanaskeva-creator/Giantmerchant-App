import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../models/customer_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/widgets/app_bar_add_button.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../orders/new_order_screen.dart';
import '../payments/widgets/record_payment_dialog.dart';
import '../payments/widgets/record_payment_sheet.dart';
import 'add_customer_screen.dart';
import 'customer_detail_screen.dart';
import 'widgets/beat_filter_dropdown.dart';
import 'widgets/customer_card.dart';
import 'widgets/customer_location_sheet.dart';

/// Searchable list of Giant Merchants merchant & retail customers with Beat
/// dropdown filter, name/phone search, and All / Assigned to me tabs.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({
    super.key,
    this.embedded = false,
  });

  final bool embedded;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedBeat;
  bool _assignedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCollectForCustomer(
    BuildContext context,
    SalesDataService service,
    CustomerModel customer,
  ) async {
    final pendingInvoices = service
        .invoicesForCustomer(customer.id)
        .where((inv) => service.outstandingForInvoice(inv) > 0.01)
        .toList();
    if (pendingInvoices.isNotEmpty) {
      final target = pendingInvoices.first;
      await RecordPaymentDialog.show(
        context,
        invoice: target,
        outstandingBalance: service.outstandingForInvoice(target),
      );
      return;
    }
    await RecordPaymentSheet.show(
      context,
      initialCustomer: customer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final allCustomers = service.customers;
    final assignedCustomers =
        allCustomers.where((c) => c.isAssigned).toList();

    final baseList = _assignedOnly ? assignedCustomers : allCustomers;
    final beatCounts = <String, int>{
      for (final beat in service.beats) beat: 0,
    };
    for (final c in baseList) {
      beatCounts[c.beat] = (beatCounts[c.beat] ?? 0) + 1;
    }

    final filteredCustomers = baseList.where((c) {
      if (_selectedBeat != null && c.beat != _selectedBeat) return false;
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return c.shopName.toLowerCase().contains(q) ||
          c.contactName.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.beat.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q);
    }).toList();

    final bodyContent = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntCard(
            borderRadius: AppSpacing.radiusLg,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                BeatFilterDropdown(
                  beats: service.beats,
                  beatCounts: beatCounts,
                  totalCount: baseList.length,
                  selectedBeat: _selectedBeat,
                  onBeatSelected: (beat) =>
                      setState(() => _selectedBeat = beat),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('customers_search_input'),
                  controller: _searchController,
                  onChanged: (val) =>
                      setState(() => _searchQuery = val.trim()),
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.colorText,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search name or phone',
                    filled: true,
                    fillColor: AppColors.colorBgLayout,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.brandGoldDeep,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.colorTextTertiary,
                            ),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      borderSide:
                          const BorderSide(color: AppColors.colorBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      borderSide:
                          const BorderSide(color: AppColors.colorBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.colorBgLayout,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(color: AppColors.colorBorderSecondary),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _CustomerScopeTab(
                          key: const Key('customers_tab_all'),
                          label: 'All (${allCustomers.length})',
                          selected: !_assignedOnly,
                          onTap: () => setState(() => _assignedOnly = false),
                        ),
                      ),
                      Expanded(
                        child: _CustomerScopeTab(
                          key: const Key('customers_tab_assigned'),
                          label: 'Assigned to me (${assignedCustomers.length})',
                          selected: _assignedOnly,
                          onTap: () => setState(() => _assignedOnly = true),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Padding(
            padding: EdgeInsets.only(left: 2, bottom: AppSpacing.xs),
            child: Text(
              'CUSTOMERS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
                color: AppColors.colorTextSecondary,
              ),
            ),
          ),
          if (filteredCustomers.isEmpty)
            const AntCard(
              borderRadius: AppSpacing.radiusXl,
              child: AntEmptyState(
                description: 'No matching customers found',
              ),
            )
          else
            Column(
              children: filteredCustomers
                  .map(
                    (customer) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: CustomerCard(
                        customer: customer,
                        ordersCount: service.orderCountForCustomer(customer.id),
                        dueAmount:
                            service.invoiceOutstandingForCustomer(customer.id),
                        onLocationTap: customer.isAssigned
                            ? () => CustomerLocationSheet.show(
                                  context,
                                  customer: customer,
                                )
                            : null,
                        onCollectTap: () => _openCollectForCustomer(
                          context,
                          service,
                          customer,
                        ),
                        onNewOrderTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  NewOrderScreen(initialCustomer: customer),
                            ),
                          );
                        },
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CustomerDetailScreen(
                                customerId: customer.id,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );

    if (widget.embedded) return bodyContent;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        title: 'Customers',
        showLogo: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AppBarAddButton(
              key: const Key('customers_appbar_add_btn'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AddCustomerScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: bodyContent,
    );
  }
}

class _CustomerScopeTab extends StatelessWidget {
  const _CustomerScopeTab({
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.colorBgContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
