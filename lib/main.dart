import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/auth_store.dart';
import 'data/profile_store.dart';
import 'data/riwayat_store.dart';
import 'data/session_store.dart';
import 'data/notif_store.dart';

import 'router/app_router.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        /// ================= SESSION =================
        ChangeNotifierProvider(create: (_) => SessionStore()),

        /// ================= AUTH =================
        ChangeNotifierProxyProvider<SessionStore, AuthStore>(
          create: (context) =>
              AuthStore(sessionStore: context.read<SessionStore>()),
          update: (context, sessionStore, authStore) {
            // JANGAN recreate AuthStore
            return authStore!;
          },
        ),

        /// ================= PROFILE =================
        ChangeNotifierProvider(create: (_) => ProfileStore()),

        /// ================= RIWAYAT =================
        ChangeNotifierProvider(create: (_) => RiwayatStore()),

        /// ================= NOTIF =================
        ChangeNotifierProvider(create: (_) => NotifStore()..init()),
      ],
      child: const GapuraEmasApp(),
    ),
  );
}

class GapuraEmasApp extends StatefulWidget {
  const GapuraEmasApp({super.key});

  @override
  State<GapuraEmasApp> createState() => _GapuraEmasAppState();
}

class _GapuraEmasAppState extends State<GapuraEmasApp> {
  @override
  void initState() {
    super.initState();

    // LOAD AUTH SESSION SATU KALI
    Future.microtask(() {
      if (mounted) {
        context.read<AuthStore>().loadSession();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gapura Emas',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AppRouter(), // ROUTE GUARD
    );
  }
}
