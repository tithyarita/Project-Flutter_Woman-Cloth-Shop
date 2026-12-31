import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';

import '../login_page.dart';
import '../services/auth_service.dart';
import 'main_shell.dart';

/// Opens the shop for people who are already signed in, else the login page.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Only the first value matters: login and logout do their own navigation.
  late final Future<User?> _user = AuthService().authStateChanges.first;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _user,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          );
        }
        return snapshot.data == null ? const LoginPage() : const MainShell();
      },
    );
  }
}
