import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/riwayat_store.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  @override
  void initState() {
    super.initState();
    // Load pertama kali via Store (BUKAN service)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RiwayatStore>().loadLatest(limit: 10);
    });
  }

  Future<void> _reload() async {
    await context.read<RiwayatStore>().loadLatest(limit: 10, force: true);
  }

  // ================= FORMAT DATETIME UNTUK RIWAYAT =================
  String _formatRiwayat(DateTime dt) {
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

    return '$dayName, ${dt.day} $monthName ${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  String _pickTime(Map<String, dynamic> it) {
    final millis = it['timeMillis'];
    if (millis is int && millis > 0) {
      return _formatRiwayat(DateTime.fromMillisecondsSinceEpoch(millis));
    }
    return (it['time'] ?? '')
        .toString(); // fallback legacy (jika ada data lama)
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RiwayatStore>(
      builder: (context, store, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Riwayat 10 Terakhir',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF505050),
                  ),
                ),
                const Divider(color: Colors.orange, thickness: 1),
                const SizedBox(height: 16),

                // ================= LOADING =================
                if (store.isLoading && !store.isInitialized)
                  const Padding(
                    padding: EdgeInsets.only(top: 30),
                    child: Center(child: CircularProgressIndicator()),
                  )
                // ================= EMPTY =================
                else if (store.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 30),
                    child: Center(
                      child: Text(
                        'Belum ada riwayat.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  )
                // ================= LIST =================
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: store.items.length,
                    itemBuilder: (context, index) {
                      final it = store.items[index];

                      return _RiwayatItem(
                        title: (it['title'] ?? '').toString(),
                        time: _pickTime(it),
                        details: (it['details'] ?? '').toString(),
                        location: (it['location'] ?? '').toString(),
                        isLastItem: index == store.items.length - 1,
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RiwayatItem extends StatelessWidget {
  final String title;
  final String time;
  final String details;
  final String location;
  final bool isLastItem;

  const _RiwayatItem({
    required this.title,
    required this.time,
    required this.details,
    required this.location,
    this.isLastItem = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 8,
          top: 8,
          child: Column(
            children: [
              Container(
                width: 10,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.orange, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (!isLastItem)
                Container(
                  width: 2,
                  height: 130,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.orange.withOpacity(0.7),
                        Colors.orange.withOpacity(0.2),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 30, bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                time,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 1),
              Text(
                details,
                style: const TextStyle(fontSize: 12, color: Colors.black45),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.orange),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      location.isEmpty ? 'Lokasi tidak terdeteksi.' : location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
