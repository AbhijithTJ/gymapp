import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/session_service.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/admin_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase already initialized: $e');
  }
  runApp(const ArnoldApp());
}

class ArnoldApp extends StatefulWidget {
  const ArnoldApp({super.key});

  @override
  State<ArnoldApp> createState() => _ArnoldAppState();
}

class _ArnoldAppState extends State<ArnoldApp> {
  final _sessionService = SessionService();
  late Future<bool> _checkSession;

  @override
  void initState() {
    super.initState();
    _checkSession = _sessionService.isUserLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arnold - Gym Management',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: FutureBuilder<bool>(
        future: _checkSession,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // If user is logged in, go to dashboard, otherwise go to splash/login
          if (snapshot.data == true) {
            return const AdminDashboardScreen();
          } else {
            return const SplashScreen();
          }
        },
      ),
    );
  }
}


