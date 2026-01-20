import 'package:flutter/foundation.dart';
import '../services/notif_service.dart';

class NotifStore extends ChangeNotifier {
  int _unreadCount = 0;
  List<Map<String, dynamic>> _latest = [];

  int get unreadCount => _unreadCount;
  List<Map<String, dynamic>> get latest => List.unmodifiable(_latest);

  // ================= INIT =================

  Future<void> init() async {
    _unreadCount = await NotifService.getUnreadCount();
    notifyListeners();
  }

  // ================= ACTIONS =================

  Future<void> loadLatest(int limit) async {
    _latest = await NotifService.getLatest(limit);
    _unreadCount = await NotifService.getUnreadCount();
    notifyListeners();
  }

  Future<void> markAllRead() async {
    await NotifService.markAllRead();
    _unreadCount = 0;
    notifyListeners();
  }

  Future<void> deleteById(String id) async {
    await NotifService.deleteById(id);
    _latest.removeWhere((n) => n['id'] == id);
    _unreadCount = await NotifService.getUnreadCount();
    notifyListeners();
  }

  Future<void> add({required String title, required String message}) async {
    await NotifService.add(title: title, message: message);
    _unreadCount++;
    notifyListeners();
  }
}
