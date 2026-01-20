import 'package:flutter/material.dart';
import '../services/session_service.dart';

class SessionStore extends ChangeNotifier {
  bool _initialized = false;
  bool _loading = false;

  List<Map<String, dynamic>> _sessions = [];
  String? _currentSessionId;

  // ================= GETTER =================

  bool get isInitialized => _initialized;
  bool get isLoading => _loading;

  List<Map<String, dynamic>> get sessions => _sessions;
  String? get currentSessionId => _currentSessionId;

  bool isCurrent(String sessionId) => _currentSessionId == sessionId;

  // ================= INIT / REFRESH =================

  Future<void>? _initFuture;

  Future<void> init({bool force = false}) async {
    if (_initialized && !force) return;
    
    // If already loading, return the existing future to wait for it
    if (_loading && _initFuture != null) {
      return _initFuture;
    }

    _loading = true;
    notifyListeners();

    _initFuture = _performInit();
    await _initFuture;
  }

  Future<void> _performInit() async {
    try {
      _sessions = await SessionService.getSessions();
      _currentSessionId = await SessionService.getCurrentSessionId();
      _initialized = true;
    } finally {
      _loading = false;
      _initFuture = null; // Reset future
      notifyListeners();
    }
  }

  // ================= ACTION =================

  /// Dipanggil SETELAH login sukses
  Future<void> startNewSession({
    required String ip,
    required String userAgent,
    required String location,
  }) async {
    if (_loading) return;

    _loading = true;
    notifyListeners();

    final id = await SessionService.startSession(
      title: 'Portal GapuraEmas Kabupaten Pasuruan',
      ip: ip,
      userAgent: userAgent,
      location: location,
    );

    _currentSessionId = id;
    _sessions = await SessionService.getSessions();

    _loading = false;
    notifyListeners();
  }

  /// Akhiri sesi
  /// return true → sesi AKTIF diakhiri (AuthStore yang logout)
  Future<bool> endSession(String sessionId) async {
    if (_loading) return false;

    _loading = true;
    notifyListeners();

    final shouldLogout = await SessionService.endSession(sessionId);

    _currentSessionId = await SessionService.getCurrentSessionId();
    _sessions = await SessionService.getSessions();

    _loading = false;
    notifyListeners();

    return shouldLogout;
  }

  /// Dipanggil saat logout normal
  /// ⚠️ HANYA hapus currentSessionId
  /// history sesi tetap ada
  Future<void> clearCurrentSession() async {
    await SessionService.clearCurrentSession();
    _currentSessionId = null;
    notifyListeners();
  }

  /// Hard reset (jarang dipakai, debug saja)
  Future<void> reset() async {
    _sessions = [];
    _currentSessionId = null;
    _initialized = false;
    notifyListeners();
  }
}
