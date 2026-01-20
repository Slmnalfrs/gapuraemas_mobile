import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';

/// ProfileService
/// --------------------------------------------------
class ProfileService {
  // ================= KEYS =================

  static const _kName = 'profile_name';
  static const _kNik = 'profile_nik';
  static const _kNoHp = 'profile_nohp';
  static const _kNoHpKuasa = 'profile_nohp_kuasa';
  static const _kAlamat = 'profile_alamat';
  static const _kTelegramChatId = 'profile_telegram_chat_id';
  static const _kProfileImagePath = 'profile_image_path';

  // ================= LOAD =================

  static Future<Map<String, dynamic>> loadProfile() async {
    final sp = await SharedPreferences.getInstance();

    return {
      'name': sp.getString(_kName) ?? '',
      'nik': sp.getString(_kNik) ?? '',
      'noHp': sp.getString(_kNoHp) ?? '',
      'noHpKuasa': sp.getString(_kNoHpKuasa) ?? '',
      'alamat': sp.getString(_kAlamat) ?? '',
      'telegramChatId': sp.getString(_kTelegramChatId) ?? '',
      'profileImagePath': sp.getString(_kProfileImagePath),
    };
  }

  // ================= SAVE =================

  /// Simpan profile + return daftar field yang berubah
  static Future<List<String>> saveProfile({
    required String name,
    required String nik,
    required String noHp,
    required String noHpKuasa,
    required String alamat,
  }) async {
    final sp = await SharedPreferences.getInstance();

    final oldName = sp.getString(_kName) ?? '';
    final oldNik = sp.getString(_kNik) ?? '';
    final oldNoHp = sp.getString(_kNoHp) ?? '';
    final oldNoHpKuasa = sp.getString(_kNoHpKuasa) ?? '';
    final oldAlamat = sp.getString(_kAlamat) ?? '';

    final changed = <String>[];

    if (oldName != name) changed.add('Nama');
    if (oldNik != nik) changed.add('NIK');
    if (oldNoHp != noHp) changed.add('No HP');
    if (oldNoHpKuasa != noHpKuasa) changed.add('No HP Kuasa');
    if (oldAlamat != alamat) changed.add('Alamat');

    await sp.setString(_kName, name);
    await sp.setString(_kNik, nik);
    await sp.setString(_kNoHp, noHp);
    await sp.setString(_kNoHpKuasa, noHpKuasa);
    await sp.setString(_kAlamat, alamat);

    return changed;
  }

  // ================= FOTO PROFIL =================

  static Future<String?> pickAndSaveProfilePhoto() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (xfile == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final ext = xfile.path.split('.').last;
    final newPath =
        '${dir.path}/profile_${DateTime.now().millisecondsSinceEpoch}.$ext';

    final savedFile = await File(xfile.path).copy(newPath);

    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kProfileImagePath, savedFile.path);

    return savedFile.path;
  }

  static Future<void> deleteProfilePhoto() async {
    final sp = await SharedPreferences.getInstance();
    final path = sp.getString(_kProfileImagePath);

    if (path != null && path.isNotEmpty) {
      final f = File(path);
      if (await f.exists()) await f.delete();
    }

    await sp.remove(_kProfileImagePath);
  }

  // ================= TELEGRAM =================

  static bool isDigitsOnly(String s) => RegExp(r'^\d+$').hasMatch(s);

  static Future<void> saveTelegramChatId(String chatId) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kTelegramChatId, chatId);
  }
}
