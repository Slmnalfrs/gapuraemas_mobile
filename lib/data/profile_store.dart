import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import '../services/notif_service.dart';

/// ProfileStore
/// --------------------------------------------------
class ProfileStore extends ChangeNotifier {
  bool _initialized = false;
  bool _loading = false;

  // ================= STATE =================

  String name = '';
  String nik = '';
  String noHp = '';
  String noHpKuasa = '';
  String alamat = '';
  String telegramChatId = '';
  String? profileImagePath;

  // ================= GETTER =================

  bool get isInitialized => _initialized;
  bool get isLoading => _loading;

  // ================= INIT =================

  Future<void> init({bool force = false}) async {
    if (_initialized && !force) return;

    _loading = true;
    notifyListeners();

    try {
      final data = await ProfileService.loadProfile();

      name = data['name'] as String? ?? '';
      nik = data['nik'] as String? ?? '';
      noHp = data['noHp'] as String? ?? '';
      noHpKuasa = data['noHpKuasa'] as String? ?? '';
      alamat = data['alamat'] as String? ?? '';
      telegramChatId = data['telegramChatId'] as String? ?? '';

      final img = data['profileImagePath'] as String?;
      profileImagePath = (img == null || img.isEmpty) ? null : img;

      _initialized = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ================= SAVE PROFILE =================

  Future<void> saveProfile({
    required String newName,
    required String newNik,
    required String newNoHp,
    required String newNoHpKuasa,
    required String newAlamat,
  }) async {
    _loading = true;
    notifyListeners();

    try {
      final changed = await ProfileService.saveProfile(
        name: newName,
        nik: newNik,
        noHp: newNoHp,
        noHpKuasa: newNoHpKuasa,
        alamat: newAlamat,
      );

      name = newName;
      nik = newNik;
      noHp = newNoHp;
      noHpKuasa = newNoHpKuasa;
      alamat = newAlamat;

      if (changed.isNotEmpty) {
        await NotifService.add(
          title: 'Personalisasi diperbarui',
          message: 'Data diperbarui: ${changed.join(', ')}',
        );
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ================= FOTO PROFIL =================

  Future<void> pickProfilePhoto() async {
    final path = await ProfileService.pickAndSaveProfilePhoto();
    if (path != null) {
      profileImagePath = path;
      notifyListeners();
    }
  }

  Future<void> deleteProfilePhoto() async {
    await ProfileService.deleteProfilePhoto();
    profileImagePath = null;
    notifyListeners();
  }

  // ================= TELEGRAM =================

  Future<bool> saveTelegramChatId(String chatId) async {
    if (chatId.isEmpty || !ProfileService.isDigitsOnly(chatId)) {
      return false;
    }

    await ProfileService.saveTelegramChatId(chatId);
    telegramChatId = chatId;

    await NotifService.add(
      title: 'Telegram diperbarui',
      message: 'Telegram berhasil dihubungkan',
    );

    notifyListeners();
    return true;
  }

  // ================= CLEAR =================

  Future<void> clear() async {
    _initialized = false;
    _loading = false;

    name = '';
    nik = '';
    noHp = '';
    noHpKuasa = '';
    alamat = '';
    telegramChatId = '';
    profileImagePath = null;

    notifyListeners();
  }
}
