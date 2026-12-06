import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'views/main_screen.dart';
import 'views/routine_screen.dart';
import 'views/login.dart';
import 'views/register.dart';
import 'views/onboarding.dart';
import 'views/secondary_screens.dart';
import 'providers/auth_provider.dart';
import 'providers/routine_provider.dart';
import 'providers/progress_provider.dart';
import 'controllers/data_controller.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RoutineProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
        ChangeNotifierProvider(create: (_) => DataController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymBrot',
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      theme: AppTheme.lightTheme,
      home: const AuthWrapper(),
      routes: {
        '/onboarding': (context) => const OnboardingFormScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const MainScreen(),
        '/routines': (context) => const RoutineScreen(),
        '/achievements': (context) => const AchievementsScreen(),
        '/challenges': (context) => const ChallengesScreen(),
        '/rewards': (context) => const RewardsScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoading) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (authProvider.isAuthenticated) {
          if (!authProvider.hasCompletedOnboarding) {
            return OnboardingFormScreen(
                email: authProvider.currentUser?.email ?? '');
          }
          return const MainScreen();
        }
        return const LoginScreen();
      },
    );
  }
}