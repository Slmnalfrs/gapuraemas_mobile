import 'dart:async';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import 'session_store.dart';

/// AuthStore
/// ------------------------------------------------------------
/// SINGLE SOURCE OF TRUTH autentikasi
/// - Menentukan login / logout
/// - Sinkron dengan SessionStore
/// - Defensive terhadap state rusak
class AuthStore extends ChangeNotifier {
  final SessionStore sessionStore;

  AuthStore({required this.sessionStore});

  bool _isLoggedIn = false;
  String? _username;
  bool _initialized = false;

  Timer? _sessionTimer;

  // ================= GETTERS =================

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;
  bool get isInitialized => _initialized;

  // ================= INIT =================

  /// Restore auth state saat app start (DEFENSIVE)
  Future<void> loadSession() async {
    await AuthService.ensureDefaults();
    await sessionStore.init();

    final email = await AuthService.getStoredEmail();
    final currentSessionId = sessionStore.currentSessionId;

    // ❌ STATE TIDAK VALID → FORCE LOGOUT
    if (email == null || email.isEmpty || currentSessionId == null) {
      await _forceLogout();
      _initialized = true;
      notifyListeners();
      return;
    }

    // ✅ STATE VALID
    _isLoggedIn = true;
    _username = email;
    _startSessionTimer();

    _initialized = true;
    notifyListeners();
  }

  // ================= LOGIN =================

  /// Login PASSWORD (TRANSACTIONAL)
  Future<bool> loginWithPassword({
    required String email,
    required String password,
  }) async {
    // 1️⃣ AUTH
    final ok = await AuthService.loginWithPassword(
      email: email,
      password: password,
    );
    if (!ok) return false;

    try {
      // 2️⃣ SESSION
      await sessionStore.startNewSession(
        ip: '127.0.0.1',
        userAgent: 'Web Flutter Client',
        location: 'Lokasi tidak terdeteksi.',
      );

      // 3️⃣ FINALIZE LOGIN
      _isLoggedIn = true;
      _username = email.trim();
      _startSessionTimer();
      notifyListeners();
      return true;
    } catch (_) {
      // ❌ ROLLBACK TOTAL
      await _forceLogout();
      return false;
    }
  }

  /// Login Google (TRANSACTIONAL)
  Future<bool> loginWithGoogle({String? email}) async {
    try {
      final userEmail = await AuthService.loginWithGoogleDummy(email: email);

      await sessionStore.startNewSession(
        ip: '127.0.0.1',
        userAgent: 'Google Sign-In',
        location: 'Lokasi tidak terdeteksi.',
      );

      _isLoggedIn = true;
      _username = userEmail;
      _startSessionTimer();
      notifyListeners();
      return true;
    } catch (_) {
      await _forceLogout();
      return false;
    }
  }

  // ================= LOGOUT =================

  /// Logout normal (user action / timeout)
  Future<void> logout() async {
    await _forceLogout();
    notifyListeners();
  }

  /// Logout defensif (INTERNAL)
  Future<void> _forceLogout() async {
    _clearSessionTimer();

    await AuthService.clearUserData();
    await sessionStore.clearCurrentSession();

    _isLoggedIn = false;
    _username = null;
  }

  // ================= SESSION TIMER =================

  void _startSessionTimer({Duration duration = const Duration(minutes: 30)}) {
    _sessionTimer?.cancel();

    _sessionTimer = Timer(duration, () async {
      await logout();
    });
  }

  void _clearSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
  }

  @override
  void dispose() {
    _clearSessionTimer();
    super.dispose();
  }
}
