import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'config/theme_config.dart';
import 'services/firebase_service.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp();
  
  final storageService = StorageService();
  await storageService.init();
  
  final notificationService = NotificationService();
  await notificationService.initialize();
  
  final firebaseService = FirebaseService(
    storageService: storageService,
    notificationService: notificationService,
  );
  await firebaseService.initialize();
  
  runApp(MyApp(
    storageService: storageService,
    firebaseService: firebaseService,
    notificationService: notificationService,
  ));
}

class MyApp extends StatelessWidget {
  final StorageService storageService;
  final FirebaseService firebaseService;
  final NotificationService notificationService;

  const MyApp({
    Key? key,
    required this.storageService,
    required this.firebaseService,
    required this.notificationService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(
            storageService: storageService,
            firebaseService: firebaseService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(
            storageService: storageService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Secure App',
        theme: ThemeConfig.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, _) {
        if (authViewModel.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Colors.green,
              ),
            ),
          );
        }
        
        return authViewModel.isAuthenticated 
            ? const HomeView() 
            : const LoginView();
      },
    );
  }
}