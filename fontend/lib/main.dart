import 'package:flutter/material.dart';
// Firebase removed for web builds; initialize Firebase on mobile when packages are present.
import 'screens/auth/login_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/register_screen.dart' as register; // Add alias
import 'screens/auth/register_step2_screen.dart' as register_step2; // Add alias
import 'screens/auth/reset_password_screen.dart';
import 'screens/home/home_screen.dart'; // or the correct path
import 'screens/main_navigation_screen.dart';
import 'dart:developer' as dev;

// ignore: unused_import
import 'services/api_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async 
{
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    dev.log('Firebase initialized', name: 'FirebaseInit');
  } catch (e, st) {
    dev.log(
      'Firebase init failed: $e',
      name: 'FirebaseInit',
      error: e,
      stackTrace: st,
    );
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fullstack App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/': (context) => const LoginScreen(),
        '/register': (context) => const register.RegisterScreen(), // Use alias
        '/register_step2': (context) =>
            const register_step2.RegisterStep2Screen(
              // Use alias
              name: '',
              email: '',
              password: '',
            ),
        '/home': (context) => const HomeScreen(),
        '/dashboard_screen': (context) => const MainNavigationScreen(),
      },
      // No Supabase observer: Firebase auth flows will be handled in UI
      onGenerateRoute: (settings) {
        if (settings.name != null &&
            settings.name!.startsWith('/reset-password/')) {
          final token = settings.name!.split('/').last;
          return MaterialPageRoute(
            builder: (context) => ResetPasswordScreen(token: token),
          );
        }
        return null;
      },
    );
  }
}

// Supabase removed from this build. All social sign-in flows use Firebase now.
