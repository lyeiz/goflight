import 'package:flutter/material.dart';

class Notification {
  final String id;
  final String title;
  final String message;
  final String type; // 'booking', 'promotion', 'reminder', 'system'
  final DateTime createdAt;
  final bool isRead;
  final String? actionUrl;
  final String? icon;

  const Notification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.actionUrl,
    this.icon,
  });

  Notification copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    DateTime? createdAt,
    bool? isRead,
    String? actionUrl,
    String? icon,
  }) {
    return Notification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      actionUrl: actionUrl ?? this.actionUrl,
      icon: icon ?? this.icon,
    );
  }
}

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();

  List<Notification> notifications = [];
  int unreadCount = 0;

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> initialize() async {
    _loadNotifications();
  }

  void _loadNotifications() {
    // Di production, load dari backend atau local storage
    // Untuk sementara, kita initialize dengan empty list
    _updateUnreadCount();
  }

  void _updateUnreadCount() {
    unreadCount = notifications.where((n) => !n.isRead).length;
    notifyListeners();
  }

  // Add notification
  void addNotification(Notification notification) {
    notifications.insert(0, notification);
    _updateUnreadCount();
    notifyListeners();
  }

  // Mark as read
  void markAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      _updateUnreadCount();
      notifyListeners();
    }
  }

  // Mark all as read
  void markAllAsRead() {
    notifications = notifications.map((n) => n.copyWith(isRead: true)).toList();
    _updateUnreadCount();
    notifyListeners();
  }

  // Delete notification
  void deleteNotification(String notificationId) {
    notifications.removeWhere((n) => n.id == notificationId);
    _updateUnreadCount();
    notifyListeners();
  }

  // Get notification by type
  List<Notification> getNotificationsByType(String type) {
    return notifications.where((n) => n.type == type).toList();
  }

  // Get recent notifications
  List<Notification> getRecentNotifications({int limit = 10}) {
    return notifications.take(limit).toList();
  }

  // Create booking notification
  void createBookingNotification(
      String bookingId, String passengerName, String route) {
    addNotification(
      Notification(
        id: 'booking_$bookingId',
        title: '✈️ Pemesanan Berhasil',
        message: 'Tiket untuk $passengerName ($route) telah dikonfirmasi',
        type: 'booking',
        createdAt: DateTime.now(),
        actionUrl: '/booking/$bookingId',
        icon: '✈️',
      ),
    );
  }

  // Create promotion notification
  void createPromotionNotification(String promoCode, String discount) {
    addNotification(
      Notification(
        id: 'promo_${DateTime.now().millisecondsSinceEpoch}',
        title: '🎉 Promo Terbaru',
        message: 'Dapatkan diskon $discount dengan kode $promoCode',
        type: 'promotion',
        createdAt: DateTime.now(),
        actionUrl: '/promo/$promoCode/$discount',
        icon: '🎉',
      ),
    );
  }

  // Create reminder notification
  void createReminderNotification(
      String bookingId, String title, String message) {
    addNotification(
      Notification(
        id: 'reminder_$bookingId',
        title: '⏰ Pengingat: $title',
        message: message,
        type: 'reminder',
        createdAt: DateTime.now(),
        actionUrl: '/booking/$bookingId',
        icon: '⏰',
      ),
    );
  }

  // Create system notification
  void createSystemNotification(String title, String message) {
    addNotification(
      Notification(
        id: 'system_${DateTime.now().millisecondsSinceEpoch}',
        title: '📢 $title',
        message: message,
        type: 'system',
        createdAt: DateTime.now(),
        icon: '📢',
      ),
    );
  }

  // Flight delay notification
  void createFlightDelayNotification(
      String flightId, String airline, int delayMinutes) {
    addNotification(
      Notification(
        id: 'delay_$flightId',
        title: '⚠️ Penundaan Penerbangan',
        message: 'Penerbangan $airline terlambat ~$delayMinutes menit',
        type: 'system',
        createdAt: DateTime.now(),
        actionUrl: '/flight_status/$flightId',
        icon: '⚠️',
      ),
    );
  }

  // Payment notification
  void createPaymentNotification(
      String bookingId, String amount, String status) {
    final icon = status == 'success' ? '✅' : '❌';
    addNotification(
      Notification(
        id: 'payment_$bookingId',
        title: '$icon Pembayaran $status',
        message:
            'Pembayaran Rp${_formatCurrency(double.parse(amount))} untuk booking $bookingId',
        type: 'booking',
        createdAt: DateTime.now(),
        actionUrl: '/booking/$bookingId',
        icon: icon,
      ),
    );
  }

  // Special offer notification
  void createSpecialOfferNotification(
      String flightId, String destination, String discount) {
    addNotification(
      Notification(
        id: 'offer_$flightId',
        title: '⭐ Penawaran Spesial',
        message: 'Diskon $discount untuk penerbangan ke $destination!',
        type: 'promotion',
        createdAt: DateTime.now(),
        actionUrl: '/flight/$flightId',
        icon: '⭐',
      ),
    );
  }

  String _formatCurrency(double value) {
    final intVal = value.round();
    final s = intVal.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idxFromEnd = s.length - i;
      buf.write(s[i]);
      if (idxFromEnd > 1 && idxFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return buf.toString();
  }
}
