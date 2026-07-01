import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth_screen.dart';
import 'screens/layout_shell.dart';
import 'screens/notifications_screen.dart';
import 'screens/education_screen.dart';
import 'screens/profile_screen.dart';
import 'services/app_state.dart';
import 'services/auth_provider.dart';
import 'services/storage_service.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const OvaApp());
}

class OvaApp extends StatelessWidget {
  const OvaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp(
        title: 'Ova AI',
        theme: buildAppTheme(),
        routes: {
          '/': (_) => const AuthGate(),
          '/notifications': (_) => const NotificationsScreen(),
          '/education': (_) => const EducationScreen(),
          '/profile': (_) => const ProfileScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.user == null) {
      return const AuthScreen();
    }

    return const LayoutShell();
  }
}
