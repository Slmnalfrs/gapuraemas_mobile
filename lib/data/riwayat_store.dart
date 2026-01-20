import 'package:flutter/foundation.dart';
import '../services/riwayat_service.dart';

class RiwayatStore extends ChangeNotifier {
  List<Map<String, dynamic>> _items = [];
  bool _loading = false;
  bool _initialized = false;

  List<Map<String, dynamic>> get items => _items;
  bool get isLoading => _loading;
  bool get isInitialized => _initialized;

  /// Load awal / refresh manual
  Future<void> loadLatest({int limit = 10, bool force = false}) async {
    if (_loading) return;
    if (_initialized && !force) return;

    _loading = true;
    notifyListeners();

    try {
      _items = await RiwayatService.getLatest(limit: limit);
      _initialized = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Tambah riwayat baru (dipanggil dari fitur lain)
  /// occurredAt DIKIRIM DARI LUAR (lebih konsisten)
  Future<void> add({
    required String title,
    required DateTime occurredAt,
    required String ip,
    required String userAgent,
    required String location,
  }) async {
    await RiwayatService.add(
      title: title,
      occurredAt: occurredAt,
      ip: ip,
      userAgent: userAgent,
      location: location,
    );

    // Update state lokal TANPA fetch ulang
    _items.insert(0, {
      'title': title,
      'timeMillis': occurredAt.millisecondsSinceEpoch,
      'details': 'IP : $ip\nUA:$userAgent',
      'location': location,
    });

    // jaga max 10
    if (_items.length > 10) {
      _items.removeRange(10, _items.length);
    }

    notifyListeners();
  }

  Future<void> clear() async {
    await RiwayatService.clear();
    _items = [];
    _initialized = false;
    notifyListeners();
  }
}
