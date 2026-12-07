import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../models/notification_model.dart';
import '../../services/sales_data_service.dart';
import '../../shared/components/ant_card.dart';
import '../../shared/components/ant_empty_state.dart';
import '../../shared/components/ant_tag.dart';
import '../../shared/widgets/giant_merchants_app_bar.dart';
import '../customers/customer_detail_screen.dart';
import '../invoices/invoice_details_screen.dart';
import '../orders/order_details_screen.dart';

/// Displays sales notifications linked to the top-bar bell badge.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final service = SalesScope.of(context);
    final items = service.notifications;

    return Scaffold(
      backgroundColor: AppColors.colorBgLayout,
      appBar: GiantMerchantsAppBar(
        title: 'Notifications',
        showLogo: false,
        actions: [
          if (service.unreadNotificationsCount > 0)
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
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: items.isEmpty
            ? const AntCard(
                borderRadius: AppSpacing.radiusXl,
                child: AntEmptyState(description: 'No notifications yet'),
              )
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final notif = items[index];
                  final hasTarget = notif.orderId != null ||
                      notif.invoiceId != null ||
                      notif.customerId != null;
                  return AntCard(
                    onTap: () => _openNotificationTarget(context, service, notif),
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
                            Text(
                              '${AppFormatters.formatReadableDate(notif.createdAt)} • ${AppFormatters.formatTime(notif.createdAt)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.colorTextTertiary,
                              ),
                            ),
                            if (hasTarget)
                              const Text(
                                'View order ›',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brandGoldDeep,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
