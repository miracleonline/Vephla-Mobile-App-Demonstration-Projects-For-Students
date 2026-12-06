import 'package:flutter/material.dart';

import 'core/di/injection_container.dart';

import 'features/auth/presentation/pages/auth_gate.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';

import 'features/dashboard/presentation/pages/dashboard_page.dart';

import 'features/auth/data/repositories/auth_repository_impl.dart';

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskFlow',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),

        useMaterial3: true,
      ),

      home: const AuthGate(),

      routes: {
        '/register': (context) => const RegisterPage(),

        '/login': (context) => const LoginPage(),

        // Protect the dashboard route.
        '/dashboard': (context) {
          final isAuthenticated =
              getIt<AuthRepositoryImpl>().isAuthenticated;

          if (!isAuthenticated) {
            return const LoginPage();
          }

          return const DashboardPage();
        },
      },
    );
  }
}