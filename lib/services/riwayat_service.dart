import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class RiwayatService {
  static const _kHistory = 'riwayat_items_v1';

  // ================= FORMAT WAKTU (LOKAL ID) =================

  static String _formatRiwayatDateTime(DateTime dt) {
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

    return '$dayName, ${dt.day} $monthName ${dt.year} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }

  // ================= WRITE =================

  static Future<void> add({
    required String title,
    required DateTime occurredAt,
    required String ip,
    required String userAgent,
    String location = 'Lokasi tidak terdeteksi.',
  }) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kHistory);

    final List<dynamic> list = raw == null ? [] : jsonDecode(raw);

    final millis = occurredAt.millisecondsSinceEpoch;

    final item = {
      'title': title,
      'timeText': _formatRiwayatDateTime(occurredAt),
      'timeMillis': millis,
      'ip': ip,
      'userAgent': userAgent,
      'location': location,
    };

    list.add(item);

    // SORT DESC BERDASARKAN WAKTU (AMAN JIKA DATA DATANG DARI MANAPUN)
    list.sort((a, b) {
      final ta = (a['timeMillis'] ?? 0) as int;
      final tb = (b['timeMillis'] ?? 0) as int;
      return tb.compareTo(ta);
    });

    // BATASI MAX 50 ITEM
    if (list.length > 50) {
      list.removeRange(50, list.length);
    }

    await sp.setString(_kHistory, jsonEncode(list));
  }

  // ================= READ =================

  /// Ambil riwayat terbaru (default 10)
  static Future<List<Map<String, dynamic>>> getLatest({int limit = 10}) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kHistory);
    if (raw == null) return [];

    final List<dynamic> list = jsonDecode(raw);
    final items = list.cast<Map<String, dynamic>>();

    if (items.length <= limit) return items;
    return items.take(limit).toList();
  }

  /// Ambil seluruh riwayat
  static Future<List<Map<String, dynamic>>> getAll() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kHistory);
    if (raw == null) return [];
    return jsonDecode(raw).cast<Map<String, dynamic>>();
  }

  // ================= CLEAR =================

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kHistory);
  }
}
