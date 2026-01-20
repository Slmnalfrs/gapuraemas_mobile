import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/auth_store.dart';
import '../data/notif_store.dart';

class AkunCard extends StatefulWidget {
  const AkunCard({super.key});

  @override
  State<AkunCard> createState() => _AkunCardState();
}

class _AkunCardState extends State<AkunCard> {
  // ================= CONTROLLERS =================
  final _oldPassC = TextEditingController();
  final _newPassC = TextEditingController();
  final _newPass2C = TextEditingController();

  final _phoneC = TextEditingController();
  final _otpC = TextEditingController();

  // ================= STATE =================
  bool _savingPass = false;
  bool _sendingOtp = false;
  bool _savingContact = false;
  bool _loggingOut = false;

  // OTP (dummy frontend)
  String? _otpSent;
  DateTime? _otpExpireAt;
  int _cooldown = 0;
  Timer? _cooldownTimer;

  // Focus nodes untuk dynamic border
  final _oldPassFocus = FocusNode();
  final _newPassFocus = FocusNode();
  final _newPass2Focus = FocusNode();
  final _phoneFocus = FocusNode();
  final _otpFocus = FocusNode();

  @override
  void dispose() {
    _oldPassC.dispose();
    _newPassC.dispose();
    _newPass2C.dispose();
    _phoneC.dispose();
    _otpC.dispose();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // =============================================================
  // PASSWORD (DUMMY – SIAP DIGANTI API)
  // =============================================================
  Future<void> _changePassword() async {
    final oldP = _oldPassC.text.trim();
    final newP = _newPassC.text.trim();
    final newP2 = _newPass2C.text.trim();

    if (oldP.isEmpty || newP.isEmpty || newP2.isEmpty) {
      _snack('Lengkapi semua field password');
      return;
    }

    if (newP.length < 6) {
      _snack('Password baru minimal 6 karakter');
      return;
    }

    if (newP != newP2) {
      _snack('Konfirmasi password tidak sama');
      return;
    }

    setState(() => _savingPass = true);
    try {
      // ⛔ Dummy only – backend nanti
      await Future.delayed(const Duration(milliseconds: 600));

      if (!mounted) return;

      await context.read<NotifStore>().add(
        title: 'Keamanan diperbarui',
        message: 'Password berhasil diperbarui.',
      );

      _oldPassC.clear();
      _newPassC.clear();
      _newPass2C.clear();

      _snack('Password berhasil diperbarui');
    } finally {
      if (mounted) setState(() => _savingPass = false);
    }
  }

  // =============================================================
  // OTP (DUMMY FRONTEND)
  // =============================================================
  String _genOtp() {
    final r = Random();
    return List.generate(6, (_) => r.nextInt(10)).join();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldown = seconds);

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_cooldown <= 1) {
        t.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  Future<void> _sendOtp() async {
    if (_cooldown > 0) return;

    setState(() => _sendingOtp = true);
    try {
      final otp = _genOtp();
      _otpSent = otp;
      _otpExpireAt = DateTime.now().add(const Duration(minutes: 3));
      _startCooldown(60);

      _snack('OTP dummy: $otp');
    } finally {
      if (mounted) setState(() => _sendingOtp = false);
    }
  }

  bool _isOtpValid(String input) {
    if (_otpSent == null || _otpExpireAt == null) return false;
    if (DateTime.now().isAfter(_otpExpireAt!)) return false;
    return input == _otpSent;
  }

  Future<void> _savePhone() async {
    final phone = _phoneC.text.trim();
    final otp = _otpC.text.trim();

    if (phone.isEmpty) {
      _snack('Masukkan nomor HP');
      return;
    }
    if (otp.isEmpty || !_isOtpValid(otp)) {
      _snack('OTP salah atau kadaluarsa');
      return;
    }

    setState(() => _savingContact = true);
    try {
      await context.read<NotifStore>().add(
        title: 'Kontak diperbarui',
        message: 'Nomor HP berhasil diperbarui.',
      );

      _phoneC.clear();
      _otpC.clear();
      _otpSent = null;
      _otpExpireAt = null;

      _snack('Nomor HP berhasil diperbarui');
    } finally {
      if (mounted) setState(() => _savingContact = false);
    }
  }

  // =============================================================
  // LOGOUT (SATU PINTU)
  // =============================================================
  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    try {
      await context.read<AuthStore>().logout();
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  // =============================================================
  // UI - REDESIGN SESUAI DESAIN LU
  // =============================================================
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),

          // ================= UBAH PASSWORD =================
          _buildSectionCard(
            title: 'Ubah Sandi',
            child: Column(
              children: [
                _dynamicInput(_oldPassC, _oldPassFocus, 'Password Lama', obscure: true),
                const SizedBox(height: 12),
                _dynamicInput(_newPassC, _newPassFocus, 'Password Baru', obscure: true),
                const SizedBox(height: 12),
                _dynamicInput(_newPass2C, _newPass2Focus, 'Password Baru (ulang)', obscure: true),
                const SizedBox(height: 24),
                _orangeButton(
                  label: 'Simpan',
                  loading: _savingPass,
                  onPressed: _changePassword,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ================= EMAIL & KONTAK =================
          _buildSectionCard(
            title: 'Email & Kontak',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Email Saat Ini', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(auth.username ?? 'email@contoh.com', style: const TextStyle(color: Colors.black54)),
                ),
                const SizedBox(height: 24),

                const Text('Nomor HP Baru', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                _dynamicInput(_phoneC, _phoneFocus, 'Masukkan Nomor HP Baru'),
                const SizedBox(height: 12),
                _orangeOutlineButton(
                  label: _cooldown > 0 ? 'Kirim OTP (${_cooldown}s)' : 'Kirim OTP',
                  loading: _sendingOtp,
                  onPressed: _sendOtp,
                ),
                const SizedBox(height: 12),
                _dynamicInput(_otpC, _otpFocus, 'Masukkan Kode OTP'),
                const SizedBox(height: 24),
                _orangeButton(
                  label: 'Simpan',
                  loading: _savingContact,
                  onPressed: _savePhone,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ================= AKUN TERHUBUNG =================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                const Text(
                  'Akun yang terhubung',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(color: Colors.orange, thickness: 1.5),
                const SizedBox(height: 16),

                // Content
                Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Profile Photo
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.orange, width: 1),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/profile.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, error, stackTrace) => const Icon(
                                  Icons.account_circle,
                                  size: 70,
                                  color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Name & Email
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                auth.username ?? 'Pengguna',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                auth.username ?? 'email@contoh.com',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Disconnect Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _confirmDisconnect(context, auth),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF0000),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Putuskan Tautan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= UI HELPERS (UPDATE) =================
  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87)),
          const SizedBox(height: 12),
          const Divider(color: Colors.orange, thickness: 1.5),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _dynamicInput(
    TextEditingController controller,
    FocusNode focusNode,
    String label, {
    bool obscure = false,
  }) {
    return AnimatedBuilder(
      animation: Listenable.merge([focusNode, controller]),
      builder: (context, _) {
        final bool active = controller.text.isNotEmpty || focusNode.hasFocus;
        return TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscure,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: active ? Colors.orange : Colors.grey.shade600),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: active ? Colors.orange : Colors.grey.shade300, width: 1.2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 1.8),
            ),
          ),
        );
      },
    );
  }

  Widget _orangeButton({
    required String label,
    required bool loading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
            : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
    );
  }

  Widget _orangeOutlineButton({
    required String label,
    required bool loading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity, 
      height: 40,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.orange,
          side: const BorderSide(color: Colors.orange, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: loading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.orange, strokeWidth: 3))
            : Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
      ),
    );
  }

  void _confirmDisconnect(BuildContext context, AuthStore auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Putuskan Tautan?'),
        content: const Text(
          'Apakah Anda yakin ingin memutuskan tautan akun Google ini? Anda harus login ulang nanti.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey,
              side: const BorderSide(color: Colors.grey),
            ),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
  }
}