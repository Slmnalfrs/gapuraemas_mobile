import 'package:flutter/material.dart';

/// SplashPage
/// ------------------------------------------------------------
/// Ditampilkan saat aplikasi:
/// - menunggu AuthStore.loadSession()
/// - sebelum memutuskan Login / Beranda
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
