import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../config/firebase_config.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);

    const androidChannel = AndroidNotificationChannel(
      FirebaseConfig.notificationChannelId,
      FirebaseConfig.notificationChannelName,
      description: 'Canal para notificaciones de seguridad',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation
            <AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> showDataWipedNotification() async {
    const androidDetails = AndroidNotificationDetails(
      FirebaseConfig.notificationChannelId,
      FirebaseConfig.notificationChannelName,
      channelDescription: 'Notificacion de eliminacion de datos',
      importance: Importance.high,
      priority: Priority.high,
      color: Color.fromARGB(0, 8, 109, 75),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      0,
      'Datos Eliminados',
      'Los datos sensibles han sido eliminados de forma remota',
      details,
    );
  }
}