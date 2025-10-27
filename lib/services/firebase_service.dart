import 'package:firebase_messaging/firebase_messaging.dart';
import '../config/firebase_config.dart';
import 'storage_service.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Mensaje recibido en background: ${message.messageId}');
  
  if (message.data['command'] == FirebaseConfig.wipeDataCommand) {
    final storageService = StorageService();
    await storageService.init();
    await storageService.wipeAllSensitiveData();
    print('Datos sensibles eliminados desde background');
  }
}

class FirebaseService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final StorageService storageService;
  final NotificationService notificationService;

  FirebaseService({
    required this.storageService,
    required this.notificationService,
  });

  Future<void> initialize() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Permisos de notificacion concedidos');
    }

    String? token = await _firebaseMessaging.getToken();
    if (token != null) {
      print('FCM Token: $token');
      await storageService.saveFCMToken(token);
    }

    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('FCM Token actualizado: $newToken');
      storageService.saveFCMToken(newToken);
    });

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Mensaje recibido en foreground: ${message.messageId}');
      _handleMessage(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('App abierta desde notificacion: ${message.messageId}');
      _handleMessage(message);
    });

    RemoteMessage? initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      print('App iniciada desde notificacion: ${initialMessage.messageId}');
      _handleMessage(initialMessage);
    }
  }

  Future<void> _handleMessage(RemoteMessage message) async {
    print('Datos del mensaje: ${message.data}');

    if (message.data['command'] == FirebaseConfig.wipeDataCommand) {
      print('Comando de eliminacion recibido');
      await _wipeSensitiveData();
    }
  }

  Future<void> _wipeSensitiveData() async {
    try {
      await storageService.wipeAllSensitiveData();
      await notificationService.showDataWipedNotification();
      print('Datos sensibles eliminados exitosamente');
    } catch (e) {
      print('Error al eliminar datos: $e');
    }
  }

  Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }
}