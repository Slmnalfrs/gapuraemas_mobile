import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/auth_store.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  bool _obscure = true;
  bool _loading = false;

  static const _green = Color(0xFF2DBE7E);
  static const _googleRed = Color(0xFFE53935);
  static const _fieldFill = Color(0xFFF5F5F5);

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _unfocus() {
    FocusScope.of(context).unfocus();
  }

  // ================= LOGIN PASSWORD =================

  Future<void> _doLogin() async {
    if (_loading) return;

    _unfocus();

    final email = _emailC.text.trim();
    final pass = _passC.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      _snack('Email/Username/NIP dan kata sandi wajib diisi');
      return;
    }

    setState(() => _loading = true);

    try {
      final auth = context.read<AuthStore>();
      final ok = await auth.loginWithPassword(email: email, password: pass);

      if (!mounted) return;

      if (!ok) {
        _snack('Email/Username/NIP atau kata sandi salah');
        return;
      }

      // ✅ SUKSES
      _emailC.clear();
      _passC.clear();
    } catch (_) {
      if (mounted) {
        _snack('Terjadi kesalahan saat login');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // ================= LOGIN GOOGLE =================

  Future<void> _onGoogleLogin() async {
    if (_loading) return;

    _unfocus();
    setState(() => _loading = true);

    try {
      final auth = context.read<AuthStore>();
      await auth.loginWithGoogle();

      if (!mounted) return;

      _emailC.clear();
      _passC.clear();
    } catch (_) {
      if (mounted) {
        _snack('Login Google gagal');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  InputDecoration _inputDecoration({required String hint, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE6E6E6)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE6E6E6)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: _green, width: 1.2),
      ),
      suffixIcon: suffixIcon,
    );
  }

  // ================= UI =================
  // ❗️DESAIN TIDAK DIUBAH

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F1F1),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      children: [
                        Image.asset(
                          'assets/images/gapura.png',
                          height: 84,
                          width: 84,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.account_circle, size: 84),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'GAPURA EMAS',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'PEMERINTAH KABUPATEN PASURUAN',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 9.5,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Satu akses untuk semua layanan digital\nKabupaten Pasuruan',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Email/Username/NIP',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailC,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(hint: 'Username'),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Kata sandi',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passC,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _doLogin(),
                      decoration: _inputDecoration(
                        hint: 'Kata sandi',
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _doLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _green,
                          elevation: 0,
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Masuk',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _onGoogleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _googleRed,
                          elevation: 0,
                        ),
                        child: const Text(
                          'Masuk dengan akun Google',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
