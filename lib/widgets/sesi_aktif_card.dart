import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/session_store.dart';
import '../data/auth_store.dart';
import '../services/session_service.dart';
import 'akhiri_sesi_dialog.dart';

class SesiAktifCard extends StatelessWidget {
  const SesiAktifCard({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionStore = context.watch<SessionStore>();

    // 1️⃣ TUNGGU DATA SIAP
    if (!sessionStore.isInitialized || sessionStore.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2️⃣ FILTER SESI AKTIF (BELUM ENDED) + SORT TERBARU
    final activeSessions =
        sessionStore.sessions.where((e) => e['endedAtMillis'] == null).toList()
          ..sort((a, b) {
            final am = a['startedAtMillis'] as int;
            final bm = b['startedAtMillis'] as int;
            return bm.compareTo(am);
          });

    if (activeSessions.isEmpty) {
      return _emptyState();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sesi Aktif',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.orange, thickness: 1.5),
          const SizedBox(height: 16),

          ...activeSessions.map((s) {
            final id = s['id'] as String;
            final startedAt = DateTime.fromMillisecondsSinceEpoch(
              s['startedAtMillis'] as int,
            );
            final isCurrent = sessionStore.isCurrent(id);

            return _SesiAktifItem(
              key: ValueKey(id),
              title: (s['title'] ?? '').toString(),
              time: SessionService.formatSejak(startedAt),
              ipAddress: 'IP : ${s['ip']}',
              userAgent: 'User Agent : ${s['userAgent']}',
              location: (s['location'] ?? 'Lokasi tidak terdeteksi.')
                  .toString(),
              badgeText: isCurrent ? 'SESI SAAT INI' : 'SESI LAIN',
              badgeColor: isCurrent ? Colors.green : Colors.grey,
              canEnd: !isCurrent,
              onEndSession: () => _confirmEndSession(context, sessionStore, id),
            );
          }),
        ],
      ),
    );
  }

  // ================= ACTION =================

  void _confirmEndSession(
    BuildContext context,
    SessionStore sessionStore,
    String sessionId,
  ) {
    showAkhiriSesiDialog(
      context,
      onConfirm: () async {
        final shouldLogout = await sessionStore.endSession(sessionId);

        if (shouldLogout && context.mounted) {
          // 🔐 LOGOUT SATU PINTU
          await context.read<AuthStore>().logout();
        }
      },
    );
  }

  // ================= UI =================

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _boxDecoration(),
      child: const Text(
        'Tidak ada sesi aktif.',
        style: TextStyle(
          fontSize: 13,
          color: Colors.black54,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.07),
          blurRadius: 15,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

}

// ===========================================================

class _SesiAktifItem extends StatelessWidget {
  final String title;
  final String time;
  final String ipAddress;
  final String userAgent;
  final String location;
  final String badgeText;
  final Color badgeColor;
  final bool canEnd;
  final VoidCallback onEndSession;

  const _SesiAktifItem({
    super.key,
    required this.title,
    required this.time,
    required this.ipAddress,
    required this.userAgent,
    required this.location,
    required this.badgeText,
    required this.badgeColor,
    required this.canEnd,
    required this.onEndSession,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _badge(),
            ],
          ),
          const SizedBox(height: 8),
          _line(time),
          _line(ipAddress),
          _line(userAgent),
          _line(location),
          const SizedBox(height: 12),

          Center(
            child: ElevatedButton(
              onPressed: canEnd ? onEndSession : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canEnd ? Colors.red : Colors.grey,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 8,
                ),
              ),
              child: Text(
                canEnd ? 'Akhiri Sesi' : 'Sesi Saat Ini',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.black54),
      ),
    );
  }

  Widget _badge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withOpacity(0.4)),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: badgeColor,
        ),
      ),
    );
  }
}
