import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/app_feedback.dart';
import '../../core/utils/formatters.dart';
import '../../main.dart';
import '../../models/invoice_model.dart';
import '../../models/order_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/push_notification_banner.dart';
import '../invoices/invoice_details_screen.dart';
import '../notifications/notifications_screen.dart';
import '../payments/widgets/record_payment_dialog.dart';
import 'order_details_screen.dart';
import 'take_order_screen.dart';
import 'widgets/current_order_card.dart';
import 'widgets/order_card.dart';
import 'widgets/place_order_dialog.dart';

enum OrderFilterTab { all, sent, draft, outForDelivery, invoice }

/// Displays staged `Current order` review card (when marked from New Sales
/// Order), 5-tab status bar (`All`, `Sent`, `Draft`, `Out for delivery`, `Invoice`),
/// compact order cards, and auto-created invoices with per-row Record Payment.
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({
    super.key,
    this.initialTab = OrderFilterTab.all,
    this.embedded = false,
    this.approvalDelay = const Duration(seconds: 2),
  });

  final OrderFilterTab initialTab;
  final bool embedded;
  final Duration approvalDelay;

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  late OrderFilterTab _activeTab;
  Timer? _approvalTimer;
  bool _isSendingApproval = false;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  void dispose() {
    _approvalTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MyOrdersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _activeTab = widget.initialTab;
    }
  }

  void _handleSendForApproval(SalesDataService service) {
    if (_isSendingApproval) return;
    setState(() => _isSendingApproval = true);
    _approvalTimer?.cancel();
    _approvalTimer = Timer(widget.approvalDelay, () {
      if (!mounted) return;
      setState(() => _isSendingApproval = false);
      service.approveCurrentOrder();
      AppFeedback.showMessage(
        context,
        'Approval granted by office! You can now place this order.',
        isSuccess: true,
      );
    });
  }

  Future<void> _handlePlaceStagedOrder(
    BuildContext context,
    SalesDataService service,
    StagedOrderModel staged,
  ) async {
    final bufferDetail = service.checkOrderBufferDetail(
      staged.customer,
      staged.totalAmount,
    );
    if (bufferDetail.isExceeded && !staged.isApproved) {
      AppFeedback.showMessage(
        context,
        bufferDetail.summaryWithHint,
        isError: true,
      );
      return;
    }

    final confirmed = await PlaceOrderDialog.show(
      context,
      stagedOrder: staged,
    );
    if (!confirmed || !context.mounted) return;

    final created = service.commitCurrentOrder(status: OrderStatus.sent);
    if (created != null && context.mounted) {
      if (service.settings.enableOrderAlerts) {
        final inv = service.invoiceByOrderId(created.id);
        PushNotificationBanner.show(
          context,
          title: 'Order Placed Successfully',
          message:
              '${created.orderNumber} · ${created.customer.shopName} · ${AppFormatters.formatCurrency(created.totalAmount)}',
          onTap: () {
            final nav = GiantMerchantsApp.navigatorKey.currentState;
            if (nav == null) return;
            if (inv != null) {
              nav.push(
                MaterialPageRoute<void>(
                  builder: (_) => InvoiceDetailsScreen(invoiceId: inv.id),
                ),
              );
            } else {
              nav.push(
                MaterialPageRoute<void>(
                  builder: (_) => OrderDetailsScreen(
                    orderId: created.id,
                    openCustomerOnBack: true,
                  ),
                ),
              );
            }
          },
        );
      } else {
        AppFeedback.showMessage(
          context,
          'Order ${created.orderNumber} placed.',
          isSuccess: true,
        );
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(
            orderId: created.id,
            openCustomerOnBack: true,
          ),
        ),
      );
    }
  }

  void _handleSaveDraftStagedOrder(
    BuildContext context,
    SalesDataService service,
  ) {
    final created = service.commitCurrentOrder(status: OrderStatus.draft);
    if (created != null) {
      AppFeedback.showMessage(
        context,
        'Draft ${created.orderNumber} saved.',
        isSuccess: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final staged = service.currentOrder;
    final notificationBadge = service.settings.enableOrderAlerts
        ? service.unreadNotificationsCount
        : 0;
    final stagedBufferDetail = staged == null
        ? null
        : service.checkOrderBufferDetail(staged.customer, staged.totalAmount);
    final stagedPendingInvoices = staged == null
        ? const <InvoiceModel>[]
        : service
            .invoicesForCustomer(staged.customer.id)
            .where((inv) => service.outstandingForInvoice(inv) > 0.01)
            .toList();

    final isInvoiceTab = _activeTab == OrderFilterTab.invoice;
    final invoices = service.invoices;
    final orders = service.orders.where((o) {
      switch (_activeTab) {
        case OrderFilterTab.all:
          return true;
        case OrderFilterTab.sent:
          return o.status == OrderStatus.sent;
        case OrderFilterTab.draft:
          return o.status == OrderStatus.draft;
        case OrderFilterTab.outForDelivery:
          return o.status == OrderStatus.outForDelivery;
        case OrderFilterTab.invoice:
          return false;
      }
    }).toList();

    final bodyContent = SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          if (staged != null) ...[
            CurrentOrderCard(
              stagedOrder: staged,
              limitViolationSummary:
                  (stagedBufferDetail?.isExceeded ?? false)
                      ? stagedBufferDetail!.summary
                      : null,
              isSendingApproval: _isSendingApproval,
              onSendForApproval: () => _handleSendForApproval(service),
              pendingInvoices: stagedPendingInvoices,
              outstandingForInvoice: service.outstandingForInvoice,
              onCollectInvoice: (inv) {
                RecordPaymentDialog.show(
                  context,
                  invoice: inv,
                  outstandingBalance: service.outstandingForInvoice(inv),
                );
              },
              onClear: () {
                _approvalTimer?.cancel();
                _isSendingApproval = false;
                service.clearCurrentOrder();
                AppFeedback.showMessage(context, 'Current order discarded.');
              },
              onAddItem: () {
                final route = MaterialPageRoute<void>(
                  builder: (_) => TakeOrderScreen(
                    customer: staged.customer,
                    initialQuantities: staged.quantitiesMap,
                    initialCustomRates: staged.customRatesMap,
                  ),
                );
                if (widget.embedded) {
                  Navigator.of(context).push(route);
                } else {
                  Navigator.of(context).pushReplacement(route);
                }
              },
              onSaveAsDraft: () =>
                  _handleSaveDraftStagedOrder(context, service),
              onPlaceOrder: () =>
                  _handlePlaceStagedOrder(context, service, staged),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          _OrderStatusTabsBar(
            activeTab: _activeTab,
            showInvoiceDot: service.pendingInvoicesCount > 0,
            onChanged: (tab) => setState(() => _activeTab = tab),
          ),
          const SizedBox(height: 14),
          if (isInvoiceTab)
            if (invoices.isEmpty)
              const AntCard(
                borderRadius: AppSpacing.radiusXl,
                child: AntEmptyState(
                  description: 'No e-invoiced invoices yet',
                ),
              )
            else
              Column(
                children: invoices.map((invoice) {
                  final outstanding = service.outstandingForInvoice(invoice);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _MyOrdersInvoiceRowCard(
                      invoice: invoice,
                      outstanding: outstanding,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                InvoiceDetailsScreen(invoiceId: invoice.id),
                          ),
                        );
                      },
                      onRecordPayment: () {
                        RecordPaymentDialog.show(
                          context,
                          invoice: invoice,
                          outstandingBalance: outstanding,
                        );
                      },
                    ),
                  );
                }).toList(),
              )
          else if (orders.isEmpty)
            AntCard(
              borderRadius: AppSpacing.radiusXl,
              child: AntEmptyState(
                description: _activeTab == OrderFilterTab.draft
                    ? 'No draft orders saved yet'
                    : 'No orders in this status',
              ),
            )
          else
            Column(
              children: orders
                  .map(
                    (order) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: OrderCard(
                        order: order,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OrderDetailsScreen(orderId: order.id),
                            ),
                          );
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          if (staged == null)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Text(
                'Start a new order from the + button – it shows up here for review before sending.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.colorTextTertiary,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );

    if (widget.embedded) return bodyContent;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        title: 'My Orders',
        showLogo: false,
        notificationCount: notificationBadge,
        onNotificationTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const NotificationsScreen(),
            ),
          );
        },
      ),
      body: bodyContent,
    );
  }
}

class _MyOrdersInvoiceRowCard extends StatelessWidget {
  const _MyOrdersInvoiceRowCard({
    required this.invoice,
    required this.outstanding,
    required this.onTap,
    required this.onRecordPayment,
  });

  final InvoiceModel invoice;
  final double outstanding;
  final VoidCallback onTap;
  final VoidCallback onRecordPayment;

  @override
  Widget build(BuildContext context) {
    final isPending = outstanding > 0.01;

    return Container(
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
              onTap: onTap,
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
                            '${invoice.customer.shopName} · ${invoice.orderNumber} · ${AppFormatters.formatSlashDate(invoice.issuedAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.colorTextTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppFormatters.formatCurrency(invoice.amount),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.colorTextHeading,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AntTag(
                          label: isPending ? 'Outstanding' : 'Paid',
                          tone: isPending
                              ? AntTagTone.error
                              : AntTagTone.success,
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
                      onPressed: onRecordPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandGold,
                        foregroundColor: AppColors.brandDarkForestGreen,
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
    );
  }
}

class _OrderStatusTabsBar extends StatelessWidget {
  const _OrderStatusTabsBar({
    required this.activeTab,
    required this.showInvoiceDot,
    required this.onChanged,
  });

  final OrderFilterTab activeTab;
  final bool showInvoiceDot;
  final ValueChanged<OrderFilterTab> onChanged;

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
          _buildSegment('All', OrderFilterTab.all),
          _buildSegment('Sent', OrderFilterTab.sent),
          _buildSegment('Draft', OrderFilterTab.draft),
          _buildSegment('Out for\ndelivery', OrderFilterTab.outForDelivery),
          _buildSegment(
            'Invoice',
            OrderFilterTab.invoice,
            showDot: showInvoiceDot,
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(
    String label,
    OrderFilterTab tab, {
    bool showDot = false,
  }) {
    final selected = activeTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(tab),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppColors.brandGold : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.15,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? AppColors.brandDarkForestGreen
                      : AppColors.colorTextHeading,
                ),
              ),
            ),
            if (showDot)
              Positioned(
                top: 4,
                right: 6,
                child: Container(
                  width: 6,
                  height: 6,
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
