import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/profile_store.dart';

class PersonalisasiPage extends StatefulWidget {
  const PersonalisasiPage({super.key});

  @override
  State<PersonalisasiPage> createState() => _PersonalisasiPageState();
}

class _PersonalisasiPageState extends State<PersonalisasiPage> {
  final _nameC = TextEditingController();
  final _nikC = TextEditingController();
  final _noHpC = TextEditingController();
  final _noHpKuasaC = TextEditingController();
  final _alamatC = TextEditingController();
  final _telegramNikC = TextEditingController(); 
  
  // Focus nodes untuk dynamic border
  final _nameFocus = FocusNode();
  final _nikFocus = FocusNode();
  final _noHpFocus = FocusNode();
  final _noHpKuasaFocus = FocusNode();
  final _alamatFocus = FocusNode();
  final _telegramNikFocus = FocusNode();

  bool _controllerSynced = false;

  // QR Code state
  bool _qrGenerated = false;
  String _expiryDate = '';
  Timer? _expiryTimer;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileStore>().init();
    });
  }

  @override
  void dispose() {
    _nameC.dispose();
    _nikC.dispose();
    _noHpC.dispose();
    _noHpKuasaC.dispose();
    _alamatC.dispose();
    _telegramNikC.dispose();

    _nameFocus.dispose();
    _nikFocus.dispose();
    _noHpFocus.dispose();
    _noHpKuasaFocus.dispose();
    _alamatFocus.dispose();
    _telegramNikFocus.dispose();

    _expiryTimer?.cancel();
    super.dispose();
  }

  void _syncController(ProfileStore p) {
    if (_controllerSynced) return;

    _nameC.text = p.name;
    _nikC.text = p.nik;
    _noHpC.text = p.noHp;
    _noHpKuasaC.text = p.noHpKuasa;
    _alamatC.text = p.alamat;
    _telegramNikC.text = p.telegramChatId;

    _controllerSynced = true;
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> _openUrl(Uri url) async {
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _generateQrCode() {
    final expiry = DateTime.now().add(const Duration(hours: 24));
    final formatter = DateFormat('EEEE, dd MMMM yyyy HH:mm', 'id_ID');
    setState(() {
      _qrGenerated = true;
      _expiryDate = '${formatter.format(expiry)} WIB';
    });

    _snack('QR Code berhasil digenerate! Berlaku 24 jam.');

    _expiryTimer?.cancel();
    _expiryTimer = Timer(const Duration(hours: 24), () {
      if (mounted) {
        setState(() => _qrGenerated = false);
        _snack('QR Code kadaluarsa. Generate ulang!');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileStore>(
      builder: (context, profile, _) {
        if (!profile.isInitialized) {
          return const Center(child: CircularProgressIndicator(color: Colors.orange));
        }

        _syncController(profile);

        final profileImage = profile.profileImagePath != null &&
                File(profile.profileImagePath!).existsSync()
            ? Image.file(File(profile.profileImagePath!), fit: BoxFit.cover)
            : Image.asset('assets/images/profile.jpg', fit: BoxFit.cover);

        return Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personalisasi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF505050),
                  ),
                ),
                const Divider(color: Colors.orange, thickness: 1),
                const SizedBox(height: 16),

                // ================= AKUN =================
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
                      const Text(
                        'Akun',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.orange, thickness: 1.2),
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: SizedBox(width: 100, height: 100, child: profileImage),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _outlineButton('Pilih Foto', profile.pickProfilePhoto, Colors.orange),
                                const SizedBox(width: 12),
                                _dangerButton('Hapus Foto', profile.deleteProfilePhoto),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _dynamicTextField('Nama Lengkap', _nameC, _nameFocus),
                      _dynamicTextField('NIK/No KTP', _nikC, _nikFocus),
                      _dynamicTextField(
                        'No HP',
                        _noHpC,
                        _noHpFocus,
                        helperText: 'Nomor HP dapat diubah melalui menu keamanan bagian "Email & Kontak" (anda mungkin diminta untuk verifikasi whatsapp ulang)',
                        helperMaxLines: 3,
                      ),
                      _dynamicTextField(
                        'Alamat Lengkap',
                        _alamatC,
                        _alamatFocus,
                        maxLines: 4,
                        hintText: 'Jalan, No, Rumah, RT/RW, Dusun',
                      ),
                      const SizedBox(height: 28),
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: 140,
                          height: 45,
                          child: ElevatedButton(
                            onPressed: profile.isLoading
                                ? null
                                : () async {
                                    await profile.saveProfile(
                                      newName: _nameC.text.trim(),
                                      newNik: _nikC.text.trim(),
                                      newNoHp: _noHpC.text.trim(),
                                      newNoHpKuasa: _noHpKuasaC.text.trim(),
                                      newAlamat: _alamatC.text.trim(),
                                    );
                                    _snack('Data personalisasi berhasil disimpan');
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 2,
                            ),
                            child: profile.isLoading
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                                : const Text('Simpan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ================= TELEGRAM =================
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
                      const Text(
                        'Telegram Chat ID',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: Colors.orange, thickness: 1.5),
                      const SizedBox(height: 16),
                      const Text(
                        'Untuk dapat menerima notifikasi via Telegram, silahkan ikuti salah satu cara berikut:',
                        style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
                      ),
                      const SizedBox(height: 24),

                      // Cara 1 
                      RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Cara 1 ',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            TextSpan(
                              text: '(Tonton Video Tutorial)',
                              style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline, fontSize: 14),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => _openUrl(Uri.parse('https://www.youtube.com/watch?v=QXXJuVU0ncU')), // Link video lu
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                          children: [
                            const TextSpan(text: '1. Install aplikasi Telegram di HP anda. '),
                            TextSpan(
                              text: '(Klik disini apabila anda tidak bisa install, login dan membuat akun telegram)',
                              style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => _openUrl(Uri.parse('https://telegram.org/dl')), // Placeholder, ganti kalau ada link khusus
                            ),
                            const TextSpan(text: '\n2. Buka aplikasi Telegram, cari username '),
                            const TextSpan(text: '@PastiPaskabBot', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ' atau '),
                            TextSpan(
                              text: 'Link Berikut',
                              style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => _openUrl(Uri.parse('https://t.me/PastiPaskabBot')),
                            ),
                            const TextSpan(text: ' atau scan QR code berikut dengan aplikasi telegram anda.\n'),
                            const TextSpan(text: '3. Klik '),
                            const TextSpan(text: '/start', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ', lalu ketik '),
                            const TextSpan(text: '"daftar"', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ', anda akan mendapatkan pesan yang berisi '),
                            const TextSpan(text: 'Chat ID', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ' anda.\n'),
                            const TextSpan(text: '4. Masukkan '),
                            const TextSpan(text: 'Chat ID', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ' yang anda dapatkan pada input dibawah ini.\n'),
                            const TextSpan(text: '5. Jika pesan berhasil terkirim, klik tombol '),
                            const TextSpan(text: '"Hubungkan Telegram"', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ' untuk menyimpan Chat ID anda.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _dynamicTextField('Masukkan Kode', _telegramNikC, _telegramNikFocus),
                      
                      // BUTTON UJI COBA
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: OutlinedButton(
                          onPressed: () {
                            _snack('Uji coba belum diatur');
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange,
                            side: const BorderSide(color: Colors.orange),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Uji Coba', style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            final ok = await profile.saveTelegramChatId(_telegramNikC.text.trim());
                            _snack(ok ? 'Telegram berhasil dihubungkan' : 'NIK/Chat ID tidak valid');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Hubungkan Telegram', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ================= CARA 2  =================
                      const Text('Cara 2', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                          children: [
                            const TextSpan(text: '1. Install aplikasi Telegram di HP anda.'),
                            const TextSpan(text: '\n2. Klik tombol '),
                            const TextSpan(text: '"Generate QR Code"', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ' di bawah ini.'),
                            const TextSpan(text: '\n3. QR Code akan muncul, scan dengan QR scanner di HP anda yang terinstall Telegram.'),
                            const TextSpan(text: '\n4. Anda akan dialihkan ke aplikasi telegram (Klik tombol '),
                            const TextSpan(text: '"START BOT"', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ' apabila muncul).'),
                            const TextSpan(text: '\n5. Apabila berhasil, anda akan mendapatkan pesan yang menginformasikan tentang akun anda.'),
                            const TextSpan(text: '\n6. Refresh halaman ini. Telegram anda sudah terhubung ke akun '),
                            const TextSpan(text: 'gapura emas', style: TextStyle(fontWeight: FontWeight.bold)),
                            const TextSpan(text: ' dan selanjutnya anda akan menerima notifikasi aplikasi melalui telegram.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _generateQrCode,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Generate QR Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (_qrGenerated)
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade300, width: 2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Image.asset(
                                  'assets/qr_telegram_placeholder.png',
                                  width: 220,
                                  height: 220,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'QR Code berlaku hingga\n$_expiryDate',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ... (bagian _dynamicTextField, _outlineButton, _dangerButton )
  Widget _dynamicTextField(
    String label,
    TextEditingController controller,
    FocusNode focusNode, {
    int maxLines = 1,
    String? helperText,
    String? hintText,
    int? helperMaxLines,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: Listenable.merge([focusNode, controller]),
            builder: (context, child) {
              final bool hasTextOrFocus = controller.text.isNotEmpty || focusNode.hasFocus;
              return TextField(
                controller: controller,
                focusNode: focusNode,
                maxLines: maxLines,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: hasTextOrFocus ? Colors.orange : Colors.grey.shade400, width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.orange, width: 1.8),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: hasTextOrFocus ? Colors.orange : Colors.grey.shade400, width: 1.2),
                  ),
                  helperText: helperText,
                  helperMaxLines: helperMaxLines,
                  hintText: hintText,
                  helperStyle: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.2),
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _outlineButton(String text, VoidCallback onTap, Color color) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  Widget _dangerButton(String text, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red.shade600,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}