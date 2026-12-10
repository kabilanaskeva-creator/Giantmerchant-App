import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../models/invoice_model.dart';
import '../../models/notification_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../../shared/widgets/giant_merchants_bottom_nav.dart';
import '../customers/customer_detail_screen.dart';
import '../invoices/invoice_details_screen.dart';
import '../navigation/main_shell_screen.dart';
import '../orders/new_order_screen.dart';
import '../orders/order_details_screen.dart';
import '../payments/widgets/record_payment_dialog.dart';

/// Displays overdue invoice payment alerts with direct `Collect` payment
/// recording and `View invoice` navigation, alongside order & system updates.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    this.onSelectShellTab,
  });

  final ValueChanged<int>? onSelectShellTab;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  void _openNotificationTarget(
    BuildContext context,
    SalesDataService service,
    AppNotificationModel notif,
  ) {
    service.markNotificationRead(notif.id);
    if (notif.orderId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(
            orderId: notif.orderId!,
            openCustomerOnBack: true,
          ),
        ),
      );
      return;
    }
    if (notif.invoiceId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => InvoiceDetailsScreen(invoiceId: notif.invoiceId!),
        ),
      );
      return;
    }
    if (notif.customerId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CustomerDetailScreen(
            customerId: notif.customerId!,
            initialTab: 1,
          ),
        ),
      );
    }
  }

  void _openCollectDialog(
    BuildContext context,
    SalesDataService service,
    InvoiceModel invoice,
    double outstanding,
  ) {
    service.markOverdueInvoiceRead(invoice.id);
    RecordPaymentDialog.show(
      context,
      invoice: invoice,
      outstandingBalance: outstanding,
    );
  }

  void _openInvoiceDetails(
    BuildContext context,
    SalesDataService service,
    InvoiceModel invoice,
  ) {
    service.markOverdueInvoiceRead(invoice.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InvoiceDetailsScreen(invoiceId: invoice.id),
      ),
    );
  }

  void _handleFooterTabTap(BuildContext context, int index) {
    if (widget.onSelectShellTab != null) {
      Navigator.of(context).pop();
      widget.onSelectShellTab!(index);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => MainShellScreen(initialTabIndex: index),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final overdueAll = service.overdueInvoices;
    final unreadOverdueCount = service.unreadOverdueInvoicesCount;
    final totalOverdue = service.totalOverdueAmount;

    final displayedOverdue = _unreadOnly
        ? overdueAll
            .where((inv) => service.isOverdueInvoiceUnread(inv.id))
            .toList(growable: false)
        : overdueAll;

    final allUpdates = service.notifications;
    final displayedUpdates = _unreadOnly
        ? allUpdates.where((n) => !n.isRead).toList(growable: false)
        : allUpdates;

    final hasAnyUnread =
        service.unreadNotificationsCount > 0 || unreadOverdueCount > 0;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        title: 'Notifications',
        showLogo: false,
        actions: [
          if (hasAnyUnread)
            TextButton(
              onPressed: service.markAllNotificationsRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(
                  color: AppColors.brandGoldLight,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _OverdueHeroCard(
            totalOverdue: totalOverdue,
            invoiceCount: overdueAll.length,
            unreadCount: unreadOverdueCount,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'OVERDUE PAYMENTS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: AppColors.colorTextSecondary,
                  ),
                ),
              ),
              _OverdueFilterSwitch(
                allCount: overdueAll.length,
                unreadCount: unreadOverdueCount,
                unreadOnly: _unreadOnly,
                onChanged: (value) => setState(() => _unreadOnly = value),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (displayedOverdue.isEmpty)
            AntCard(
              borderRadius: AppSpacing.radiusLg,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.lg,
              ),
              child: AntEmptyState(
                description: _unreadOnly
                    ? 'No unread overdue invoices'
                    : 'No overdue invoices right now',
              ),
            )
          else
            ...List.generate(displayedOverdue.length, (index) {
              final inv = displayedOverdue[index];
              final outstanding = service.outstandingForInvoice(inv);
              final dueDate = service.dueDateForInvoice(inv);
              final overdueDays = service.overdueDaysForInvoice(inv);
              final isUnread = service.isOverdueInvoiceUnread(inv.id);
              return Padding(
                padding: EdgeInsets.only(
                  bottom:
                      index == displayedOverdue.length - 1 ? 0 : AppSpacing.sm,
                ),
                child: _OverdueInvoiceCard(
                  invoice: inv,
                  outstanding: outstanding,
                  dueDate: dueDate,
                  overdueDays: overdueDays,
                  isUnread: isUnread,
                  onCollect: () =>
                      _openCollectDialog(context, service, inv, outstanding),
                  onViewInvoice: () =>
                      _openInvoiceDetails(context, service, inv),
                ),
              );
            }),
          if (displayedUpdates.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'RECENT UPDATES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
                color: AppColors.colorTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ...List.generate(displayedUpdates.length, (index) {
              final notif = displayedUpdates[index];
              final hasTarget = notif.orderId != null ||
                  notif.invoiceId != null ||
                  notif.customerId != null;
              return Padding(
                padding: EdgeInsets.only(
                  bottom:
                      index == displayedUpdates.length - 1 ? 0 : AppSpacing.sm,
                ),
                child: _UpdateNotificationCard(
                  notif: notif,
                  hasTarget: hasTarget,
                  onTap: () => _openNotificationTarget(context, service, notif),
                ),
              );
            }),
          ],
        ],
      ),
      bottomNavigationBar: GiantMerchantsBottomNav(
        selectedIndex: -1,
        onSelectTab: (index) => _handleFooterTabTap(context, index),
        onNewOrderTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NewOrderScreen()),
        ),
      ),
    );
  }
}

class _OverdueHeroCard extends StatelessWidget {
  const _OverdueHeroCard({
    required this.totalOverdue,
    required this.invoiceCount,
    required this.unreadCount,
  });

  final double totalOverdue;
  final int invoiceCount;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.heroDarkBg, AppColors.heroDarkGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.brandGoldBorder.withValues(alpha: 0.35),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22043B29),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overdue from your customers',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.colorTextOnDarkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.formatCurrency(totalOverdue),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: totalOverdue > 0.01
                        ? const Color(0xFFFF6B6B)
                        : AppColors.brandGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$invoiceCount ${invoiceCount == 1 ? 'invoice' : 'invoices'} · $unreadCount unread',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.colorTextOnDarkSubtle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.brandGold,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.brandDarkForestGreen,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverdueFilterSwitch extends StatelessWidget {
  const _OverdueFilterSwitch({
    required this.allCount,
    required this.unreadCount,
    required this.unreadOnly,
    required this.onChanged,
  });

  final int allCount;
  final int unreadCount;
  final bool unreadOnly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.colorBorderSecondary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FilterPillButton(
            label: 'All $allCount',
            selected: !unreadOnly,
            onTap: () => onChanged(false),
          ),
          const SizedBox(width: 2),
          _FilterPillButton(
            label: 'Unread $unreadCount',
            selected: unreadOnly,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _FilterPillButton extends StatelessWidget {
  const _FilterPillButton({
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
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandGoldSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? Border.all(color: AppColors.brandGoldBorder)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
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

class _OverdueInvoiceCard extends StatelessWidget {
  const _OverdueInvoiceCard({
    required this.invoice,
    required this.outstanding,
    required this.dueDate,
    required this.overdueDays,
    required this.isUnread,
    required this.onCollect,
    required this.onViewInvoice,
  });

  final InvoiceModel invoice;
  final double outstanding;
  final DateTime dueDate;
  final int overdueDays;
  final bool isUnread;
  final VoidCallback onCollect;
  final VoidCallback onViewInvoice;

  @override
  Widget build(BuildContext context) {
    const overdueBadgeColor = Color(0xFFB71C1C);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.colorBgContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isUnread
              ? AppColors.brandGold
              : AppColors.colorBorderSecondary,
          width: isUnread ? 1.2 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg - 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onViewInvoice,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: overdueBadgeColor,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invoice.customer.shopName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.colorTextHeading,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${invoice.invoiceNumber} · due ${AppFormatters.formatSlashDate(dueDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.colorTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: overdueBadgeColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Overdue by $overdueDays ${overdueDays == 1 ? 'day' : 'days'}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppFormatters.formatCurrency(outstanding),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.colorError,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'due',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.colorTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.brandGoldSurface,
                border: Border(
                  top: BorderSide(color: AppColors.colorSplit),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: ElevatedButton.icon(
                      onPressed: onCollect,
                      icon: const Icon(
                        Icons.currency_rupee_rounded,
                        size: 14,
                        color: AppColors.brandDarkForestGreen,
                      ),
                      label: const Text(
                        'Record payment',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandDarkForestGreen,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandGold,
                        foregroundColor: AppColors.brandDarkForestGreen,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onViewInvoice,
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View invoice',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandGoldDeep,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: AppColors.brandGoldDeep,
                          ),
                        ],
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

class _UpdateNotificationCard extends StatelessWidget {
  const _UpdateNotificationCard({
    required this.notif,
    required this.hasTarget,
    required this.onTap,
  });

  final AppNotificationModel notif;
  final bool hasTarget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AntCard(
      onTap: onTap,
      borderRadius: AppSpacing.radiusLg,
      borderColor: notif.isRead
          ? AppColors.colorBorderSecondary
          : AppColors.brandGold,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  notif.title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.colorText,
                  ),
                ),
              ),
              if (!notif.isRead)
                const AntTag(
                  label: 'New',
                  tone: AntTagTone.gold,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            notif.message,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.colorTextSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${AppFormatters.formatReadableDate(notif.createdAt)} • ${AppFormatters.formatTime(notif.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.colorTextTertiary,
                  ),
                ),
              ),
              if (hasTarget) ...[
                const SizedBox(width: 8),
                const Text(
                  'View order ›',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandForestGreen,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
