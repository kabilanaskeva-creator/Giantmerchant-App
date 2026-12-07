import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../orders/new_order_screen.dart';
import '../payments/widgets/record_payment_sheet.dart';
import 'add_customer_screen.dart';
import 'customer_detail_screen.dart';
import 'widgets/customer_card.dart';

/// Searchable list of Giant Merchants merchant & retail customers.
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
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final customers = service.customers.where((c) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return c.shopName.toLowerCase().contains(q) ||
          c.contactName.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q);
    }).toList();

    final bodyContent = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: const InputDecoration(
              hintText: 'Search store name, contact, or city...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.colorTextTertiary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: customers.isEmpty
                ? const AntCard(
                    borderRadius: AppSpacing.radiusXl,
                    child: AntEmptyState(
                      description: 'No matching customers found',
                    ),
                  )
                : ListView.separated(
                    itemCount: customers.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return CustomerCard(
                        customer: customer,
                        ordersCount:
                            service.orderCountForCustomer(customer.id),
                        outstandingAmount: service
                            .invoiceOutstandingForCustomer(customer.id),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CustomerDetailScreen(
                                customerId: customer.id,
                              ),
                            ),
                          );
                        },
                        onNewOrder: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => NewOrderScreen(
                                initialCustomer: customer,
                              ),
                            ),
                          );
                        },
                        onCollectPayment: () {
                          RecordPaymentSheet.show(
                            context,
                            initialCustomer: customer,
                          );
                        },
                      );
                    },
                  ),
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
          IconButton(
            tooltip: 'Add Customer',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddCustomerScreen(),
                ),
              );
            },
            icon: const Icon(Icons.person_add_alt_1_outlined),
          ),
        ],
      ),
      body: bodyContent,
    );
  }
}
