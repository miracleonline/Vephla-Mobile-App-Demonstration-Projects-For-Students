import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';

import '../../data/models/auth_user_model.dart';

import '../../data/repositories/auth_repository_impl.dart';

import '../../../dashboard/presentation/pages/dashboard_page.dart';

import 'login_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<AuthUserModel?> _restoreFuture;

  @override
  void initState() {
    super.initState();

    _restoreSession();
  }

  void _restoreSession() {
    _restoreFuture =
        getIt<AuthRepositoryImpl>().restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthUserModel?>(
      future: _restoreFuture,

      builder: (context, snapshot) {
        if (
          snapshot.connectionState ==
          ConnectionState.waiting
        ) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),

                  SizedBox(height: 16),

                  Text('Restoring your TaskFlow session...'),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 50,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Unable to restore your session.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _restoreSession();
                        });
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginPage();
        }

        return const DashboardPage();
      },
    );
  }
}