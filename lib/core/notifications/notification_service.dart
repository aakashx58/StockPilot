import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/logging/app_logger.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/order_receipt.dart';

/// Thin, failure-safe wrapper around `flutter_local_notifications`.
///
/// Scoped to Android and iOS (as required); on every other platform it is a
/// no-op. Initialization is lazy and never throws: if platform channels are
/// unavailable (unit/widget tests, unsupported platforms) the service logs a
/// warning and skips showing notifications instead of breaking checkout.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialization;
  bool _initialized = false;
  bool _unavailable = false;

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      _unavailable = true;
      return;
    }
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_stockpilot'),
        // Permissions are requested explicitly at checkout instead of on
        // first launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      final ready = await _plugin.initialize(settings: settings);
      _initialized = ready ?? true;
      _unavailable = !_initialized;
    } catch (error) {
      _unavailable = true;
      AppLogger.warn('Local notifications unavailable: $error', tag: 'notifications');
    }
  }

  /// Requests OS notification permission at checkout.
  ///
  /// - Android 13+: runtime `POST_NOTIFICATIONS` prompt.
  /// - iOS: alert/badge/sound authorization prompt.
  ///
  /// Returns whether notifications are allowed; never throws.
  Future<bool> requestPermission() async {
    await initialize();
    if (!_initialized || _unavailable) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (error) {
      AppLogger.warn('Notification permission request failed: $error', tag: 'notifications');
    }
    return false;
  }

  /// Shows the local "Order confirmed" notification for [receipt].
  Future<void> showOrderConfirmed(OrderReceipt receipt) async {
    await initialize();
    if (!_initialized || _unavailable) return;
    final itemLabel = receipt.itemCount == 1 ? 'item' : 'items';
    final body =
        'Order ${receipt.shortId} • ${receipt.itemCount} $itemLabel • '
        '${receipt.formattedTotal}';
    try {
      const details = NotificationDetails(
        android: const AndroidNotificationDetails(
          'orders',
          'Order updates',
          channelDescription: 'Order confirmations and purchase receipts',
          icon: 'ic_stat_stockpilot',
          importance: Importance.high,
          priority: Priority.high,
          color: AppColors.logoBright,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          presentBanner: true,
          presentList: true,
        ),
      );
      await _plugin.show(
        id: receipt.id.hashCode & 0x7fffffff,
        title: 'Order confirmed',
        body: body,
        notificationDetails: details,
        payload: receipt.id,
      );
      AppLogger.info('Order notification sent: ${receipt.shortId}', tag: 'notifications');
    } catch (error) {
      AppLogger.warn('Could not show order notification: $error', tag: 'notifications');
    }
  }
}
