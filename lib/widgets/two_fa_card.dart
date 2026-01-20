import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Akun2FACard extends StatefulWidget {
  const Akun2FACard({super.key});

  @override
  State<Akun2FACard> createState() => _Akun2FACardState();
}

class _Akun2FACardState extends State<Akun2FACard> {
  static const _kSecret = 'security_2fa_secret_base32';
  static const _kEnabled = 'security_2fa_enabled';

  final _otpC = TextEditingController();

  bool _loading = true;
  bool _applying = false;

  String? _secretBase32;
  bool _enabled = false;

  final String _issuer = 'GapuraEmas';
  final String _accountName = 'user@gapuraemas';

  // Focus node untuk dynamic border OTP
  final _otpFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  @override
  void dispose() {
    _otpC.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // =============================================================
  // LOAD STATE + AUTO INIT SECRET KALAU BELUM ADA
  // =============================================================
  Future<void> _loadState() async {
    final sp = await SharedPreferences.getInstance();
    final enabled = sp.getBool(_kEnabled) ?? false;
    String? secret = sp.getString(_kSecret);

    if (!enabled && secret == null) {
      // Auto generate secret kalau belum ada dan 2FA belum aktif
      secret = _generateBase32Secret();
      await sp.setString(_kSecret, secret);
    }

    setState(() {
      _enabled = enabled;
      _secretBase32 = secret;
      _loading = false;
    });
  }

  String get _otpauthUri {
    final issuerEnc = Uri.encodeComponent(_issuer);
    final accountEnc = Uri.encodeComponent(_accountName);
    return 'otpauth://totp/$issuerEnc:$accountEnc'
        '?secret=$_secretBase32&issuer=$issuerEnc&digits=6&period=30';
  }

  // =============================================================
  // APPLY 2FA
  // =============================================================
  Future<void> _apply2fa() async {
    final otp = _otpC.text.trim();

    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      _snack('OTP harus 6 digit angka');
      return;
    }

    setState(() => _applying = true);
    try {
      if (!_verifyTotp(otp)) {
        _snack('OTP tidak valid');
        return;
      }

      final sp = await SharedPreferences.getInstance();
      await sp.setBool(_kEnabled, true);

      setState(() => _enabled = true);
      _otpC.clear();

      _snack('2FA berhasil diaktifkan');
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  // =============================================================
  // TOTP (RFC 6238)
  // =============================================================
  bool _verifyTotp(String otp) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final counter = now ~/ 30;

    return otp == _totpAt(counter) ||
        otp == _totpAt(counter - 1) ||
        otp == _totpAt(counter + 1);
  }

  String _totpAt(int counter) {
    final key = _base32Decode(_secretBase32!);
    final msg = _int64ToBytes(counter);

    final hmac = Hmac(sha1, key);
    final hash = hmac.convert(msg).bytes;

    final offset = hash.last & 0x0f;
    final binary =
        ((hash[offset] & 0x7f) << 24) |
        ((hash[offset + 1] & 0xff) << 16) |
        ((hash[offset + 2] & 0xff) << 8) |
        (hash[offset + 3] & 0xff);

    return (binary % 1000000).toString().padLeft(6, '0');
  }

  Uint8List _int64ToBytes(int v) {
    final b = ByteData(8);
    b.setInt64(0, v, Endian.big);
    return b.buffer.asUint8List();
  }

  // =============================================================
  // BASE32
  // =============================================================
  static const _b32 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  String _generateBase32Secret({int bytes = 20}) {
    final rnd = Random.secure();
    final raw = List<int>.generate(bytes, (_) => rnd.nextInt(256));
    return _base32Encode(Uint8List.fromList(raw));
  }

  String _base32Encode(Uint8List data) {
    var bits = 0, value = 0;
    final out = StringBuffer();

    for (final b in data) {
      value = (value << 8) | b;
      bits += 8;
      while (bits >= 5) {
        out.write(_b32[(value >> (bits - 5)) & 31]);
        bits -= 5;
      }
    }
    if (bits > 0) out.write(_b32[(value << (5 - bits)) & 31]);
    return out.toString();
  }

  List<int> _base32Decode(String input) {
    final clean = input.replaceAll(' ', '').toUpperCase();
    var bits = 0, value = 0;
    final out = <int>[];

    for (final ch in clean.split('')) {
      final idx = _b32.indexOf(ch);
      if (idx < 0) continue;
      value = (value << 5) | idx;
      bits += 5;
      if (bits >= 8) {
        out.add((value >> (bits - 8)) & 0xff);
        bits -= 8;
      }
    }
    return out;
  }

  // =============================================================
  // UI - QR DIPINDAH KE ATAS TEXT 2
  // =============================================================
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: Colors.orange));
    }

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
          const Text(
            'Google Authenticator',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.orange, thickness: 1.5),
          const SizedBox(height: 16),

          if (_enabled)
            const Text(
              '2FA sudah aktif dan melindungi akun Anda.',
              style: TextStyle(fontSize: 14, color: Colors.green, fontWeight: FontWeight.w600),
            )
          else ...[
            // Instruksi lengkap
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                children: [
                  const TextSpan(
                    text: 'Keamanan ini berfungsi untuk menjaga akun kamu agar tidak mudah dibobol. Kalau biasanya kamu masuk ke akun cuma pakai password, dengan aplikasi ini kamu juga perlu kode angka khusus yang muncul di Google Authenticator. Kode itu berubah setiap beberapa detik, jadi hanya kamu yang bisa tahu.\n\n',
                  ),
                  const TextSpan(
                    text: '1. Scan berikut\n',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(
                    text: 'Buka aplikasi google authenticator pada ponsel anda lalu pindai qr code berikut.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // QR code selalu tampil di sini (sekarang di atas text 2)
            if (_secretBase32 != null)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange.shade200, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: QrImageView(
                    data: _otpauthUri,
                    size: 220,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              )
            else
            const Center(child: Text('Memuat QR...', style: TextStyle(color: Colors.grey))),

            const SizedBox(height: 24),

            // Text 2 sekarang di bawah QR
            RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                children: [
                  const TextSpan(
                    text: '2. Masukkan OTP\n',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(
                    text: 'Ketikkan 6 digit kode yang tampil pada aplikasi google authenticator pada kolom berikut lalu klik "Terapkan".',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Field OTP
            AnimatedBuilder(
              animation: Listenable.merge([_otpFocus, _otpC]),
              builder: (context, _) {
                final bool active = _otpC.text.isNotEmpty || _otpFocus.hasFocus;
                return TextField(
                  controller: _otpC,
                  focusNode: _otpFocus,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
                  decoration: InputDecoration(
                    hintText: '......',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 24, letterSpacing: 8),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: active ? Colors.orange : Colors.grey.shade300, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.orange, width: 2),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Satu-satunya button: Terapkan
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _applying ? null : _apply2fa,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: _applying
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Text('Terapkan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}