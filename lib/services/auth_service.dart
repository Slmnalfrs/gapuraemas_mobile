import 'package:shared_preferences/shared_preferences.dart';

/// AuthService
/// ------------------------------------------------------------
/// TANGGUNG JAWAB:
/// - Menyimpan & membaca data autentikasi lokal (dummy)
/// - TIDAK menyimpan state login (itu tugas AuthStore)
/// - Mendukung auth hardening (timestamp login)
class AuthService {
  // ===== SharedPreferences Keys =====
  static const String kEmail = 'auth_email';
  static const String kPassword = 'auth_password';
  static const String kLinkedProvider = 'auth_linked_provider';
  static const String kLoginAtMillis = 'auth_login_at';

  // ===== Defaults (dummy) =====
  static const String defaultPassword = '123456';
  static const String defaultAdminEmail = 'admin@gapuraemas.id';
  static const String defaultGoogleEmail = 'google.user@gapuraemas.id';

  // ===========================================================
  // INIT
  // ===========================================================

  /// Pastikan password default SELALU tersedia
  /// Dipanggil oleh AuthStore saat init
  static Future<void> ensureDefaults() async {
    final sp = await SharedPreferences.getInstance();

    final storedPass = (sp.getString(kPassword) ?? '').trim();
    if (storedPass.isEmpty) {
      await sp.setString(kPassword, defaultPassword);
    }
  }

  // ===========================================================
  // LOGIN
  // ===========================================================

  /// Login dummy berbasis password lokal
  ///
  /// NOTE:
  /// - Hanya validasi + simpan data user
  /// - Tidak mengatur state login
  static Future<bool> loginWithPassword({
    required String email,
    required String password,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await ensureDefaults();

    final inputEmail = email.trim();
    final inputPass = password.trim();
    final storedPass = (sp.getString(kPassword) ?? defaultPassword).trim();

    if (inputEmail.isEmpty || inputPass.isEmpty) return false;

    // Validasi dummy
    if (inputPass != storedPass) return false;

    // Simpan identitas user
    await sp.setString(kEmail, inputEmail);
    await sp.setString(kLinkedProvider, 'password');

    // 🔐 HARDENING: simpan waktu login
    await _saveLoginTimestamp();

    return true;
  }

  /// Dummy Google login
  ///
  /// NOTE:
  /// - Tidak menyentuh password
  /// - Tidak mengatur state login
  static Future<String> loginWithGoogleDummy({String? email}) async {
    final sp = await SharedPreferences.getInstance();
    await ensureDefaults();

    final userEmail = (email ?? defaultGoogleEmail).trim();

    await sp.setString(kEmail, userEmail);
    await sp.setString(kLinkedProvider, 'google');

    // 🔐 HARDENING: simpan waktu login
    await _saveLoginTimestamp();

    return userEmail;
  }

  // ===========================================================
  // READ
  // ===========================================================

  /// Ambil email user tersimpan
  /// Dipakai AuthStore untuk restore session
  static Future<String?> getStoredEmail() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(kEmail);
  }

  /// Ambil timestamp login
  /// Dipakai AuthStore untuk validasi expiry
  static Future<int?> getLoginTimestamp() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt(kLoginAtMillis);
  }

  // ===========================================================
  // LOGOUT / CLEAR
  // ===========================================================

  /// Clear data user (dipanggil AuthStore saat logout)
  static Future<void> clearUserData() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(kEmail);
    await sp.remove(kLinkedProvider);
    await sp.remove(kLoginAtMillis);
  }

  // ===========================================================
  // INTERNAL HELPERS
  // ===========================================================

  static Future<void> _saveLoginTimestamp() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(kLoginAtMillis, DateTime.now().millisecondsSinceEpoch);
  }
}
