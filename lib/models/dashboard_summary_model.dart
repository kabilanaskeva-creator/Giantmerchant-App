import 'order_model.dart';
import 'payment_model.dart';

/// Aggregated activity for a single calendar date in the Day-by-day section.
class DailyActivitySummary {
  const DailyActivitySummary({
    required this.date,
    required this.placedOrders,
    required this.payments,
  });

  final DateTime date;
  final List<OrderModel> placedOrders;
  final List<PaymentModel> payments;

  double get totalOrderValue =>
      placedOrders.fold<double>(0.0, (sum, o) => sum + o.totalAmount);

  double get totalCollected =>
      payments.fold<double>(0.0, (sum, p) => sum + p.amount);
}

/// Aggregated dashboard metrics computed for the active date range.
class DashboardMetrics {
  const DashboardMetrics({
    required this.placedOrderAmount,
    required this.placedOrderCount,
    required this.collectedAmount,
    required this.collectedCount,
    required this.draftOrderCount,
    required this.dailySummaries,
  });

  final double placedOrderAmount;
  final int placedOrderCount;
  final double collectedAmount;
  final int collectedCount;
  final int draftOrderCount;
  final List<DailyActivitySummary> dailySummaries;

  bool get hasDayByDayActivity => dailySummaries.isNotEmpty;
}
