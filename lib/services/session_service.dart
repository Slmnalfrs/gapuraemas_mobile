import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _kSessions = 'sessions_v1';
  static const _kCurrentSessionId = 'current_session_id_v1';

  // ================= READ =================

  /// Ambil semua sesi (terurut: terbaru di atas)
  static Future<List<Map<String, dynamic>>> getSessions() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kSessions);
    if (raw == null) return [];

    final List<dynamic> list = jsonDecode(raw);
    return list.cast<Map<String, dynamic>>();
  }

  static Future<String?> getCurrentSessionId() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kCurrentSessionId);
  }

  // ================= WRITE =================

  /// Dipanggil saat login sukses
  static Future<String> startSession({
    String title = 'Portal GapuraEmas Kabupaten Pasuruan',
    required String ip,
    required String userAgent,
    required String location,
  }) async {
    final sp = await SharedPreferences.getInstance();
    final sessions = await getSessions();

    final now = DateTime.now();
    final id = now.millisecondsSinceEpoch.toString();

    final item = {
      'id': id,
      'title': title,
      'startedAtMillis': now.millisecondsSinceEpoch,
      'endedAtMillis': null,
      'ip': ip,
      'userAgent': userAgent,
      'location': location,
    };

    // sesi terbaru di atas
    sessions.insert(0, item);

    // simpan max 5 sesi
    if (sessions.length > 5) {
      sessions.removeRange(5, sessions.length);
    }

    await sp.setString(_kSessions, jsonEncode(sessions));
    await sp.setString(_kCurrentSessionId, id);

    return id;
  }

  /// Akhiri sesi
  /// return true JIKA sesi yang diakhiri adalah sesi aktif
  static Future<bool> endSession(String sessionId) async {
    final sp = await SharedPreferences.getInstance();
    final sessions = await getSessions();
    final currentId = sp.getString(_kCurrentSessionId);

    final idx = sessions.indexWhere((e) => e['id'] == sessionId);
    if (idx == -1) return false;

    sessions[idx]['endedAtMillis'] = DateTime.now().millisecondsSinceEpoch;

    await sp.setString(_kSessions, jsonEncode(sessions));

    if (currentId == sessionId) {
      await sp.remove(_kCurrentSessionId);
      return true; // ⚠️ sesi aktif diakhiri
    }

    return false;
  }

  /// Dipanggil saat logout normal
  static Future<void> clearCurrentSession() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kCurrentSessionId);
  }

  // ================= UTIL =================

  /// Formatter khusus UI
  static String formatSejak(DateTime dt) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    String two(int n) => n.toString().padLeft(2, '0');

    final dayName = days[dt.weekday - 1];
    final monthName = months[dt.month - 1];

    return 'Sejak $dayName ${dt.day} $monthName ${dt.year} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }
}
