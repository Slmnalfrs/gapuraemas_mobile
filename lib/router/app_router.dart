import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/auth_store.dart';
import '../pages/login_page.dart';
import '../pages/splash_page.dart';
import '../app_shell.dart';

/// AppRouter
/// --------------------------------------------------
/// Route guard utama aplikasi.
/// Menentukan halaman berdasarkan status autentikasi.
/// - Splash → saat auth belum siap
/// - Login  → saat belum login
/// - AppShell → saat sudah login
class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthStore>(
      builder: (context, auth, _) {
        // 1️⃣ App baru dibuka → tunggu AuthStore siap
        if (!auth.isInitialized) {
          return const SplashPage();
        }

        // 2️⃣ Belum login → LoginPage
        if (!auth.isLoggedIn) {
          return const LoginPage();
        }

        // 3️⃣ Sudah login → App utama
        return const AppShell();
      },
    );
  }
}
