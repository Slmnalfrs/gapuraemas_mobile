import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class NotifService {
  static const _kNotifs = 'notifs_v1';

  // ================= READ =================

  static Future<List<Map<String, dynamic>>> getAll() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kNotifs);
    if (raw == null) return [];
    return jsonDecode(raw).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> getLatest(int limit) async {
    final items = await getAll();
    if (items.length <= limit) return items;
    return items.take(limit).toList();
  }

  static Future<int> getUnreadCount() async {
    final items = await getAll();
    return items.where((e) => (e['read'] ?? false) == false).length;
  }

  // ================= WRITE =================

  static Future<void> add({required String title, String message = ''}) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kNotifs);
    final List<dynamic> list = raw == null ? [] : jsonDecode(raw);

    final now = DateTime.now();
    final item = {
      'id': now.microsecondsSinceEpoch.toString(),
      'title': title,
      'message': message,
      'read': false,
      'createdAt': now.millisecondsSinceEpoch,
    };

    list.insert(0, item);

    if (list.length > 50) {
      list.removeRange(50, list.length);
    }

    await sp.setString(_kNotifs, jsonEncode(list));
  }

  static Future<void> markAllRead() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kNotifs);
    if (raw == null) return;

    final List<dynamic> list = jsonDecode(raw);
    for (final e in list) {
      if (e is Map) e['read'] = true;
    }

    await sp.setString(_kNotifs, jsonEncode(list));
  }

  static Future<void> deleteById(String id) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kNotifs);
    if (raw == null) return;

    final List<dynamic> list = jsonDecode(raw);
    list.removeWhere((e) => e is Map && e['id'] == id);

    await sp.setString(_kNotifs, jsonEncode(list));
  }

  static Future<void> clearAll() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kNotifs);
  }
}
