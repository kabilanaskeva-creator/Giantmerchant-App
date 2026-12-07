/// Notification entry displayed in the bell notification center.
class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.orderId,
    this.invoiceId,
    this.customerId,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? orderId;
  final String? invoiceId;
  final String? customerId;

  AppNotificationModel copyWith({bool? isRead}) {
    return AppNotificationModel(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      orderId: orderId,
      invoiceId: invoiceId,
      customerId: customerId,
    );
  }
}
