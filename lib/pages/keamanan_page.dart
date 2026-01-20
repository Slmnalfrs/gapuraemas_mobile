import 'package:flutter/material.dart';

import '../widgets/akun_card.dart';
import '../widgets/two_fa_card.dart';
import '../widgets/sesi_aktif_card.dart';

class KeamananPage extends StatefulWidget {
  const KeamananPage({super.key});

  @override
  State<KeamananPage> createState() => _KeamananPageState();
}

class _KeamananPageState extends State<KeamananPage> {
  int _index = 0;

  static const _tabs = ['Akun', '2FA', 'Sesi Aktif'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Keamanan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF505050),
              ),
            ),
            const Divider(color: Colors.orange, thickness: 1),
            const SizedBox(height: 16),

            // ================= TAB SELECTOR =================
            _TabSwitcher(
              labels: _tabs,
              currentIndex: _index,
              onChanged: (i) => setState(() => _index = i),
            ),

            const SizedBox(height: 16),

            // ================= CONTENT =================
            IndexedStack(
              index: _index,
              children: const [AkunCard(), Akun2FACard(), SesiAktifCard()],
            ),
          ],
        ),
      ),
    );
  }
}

/// =============================================================
/// TAB SWITCHER (Reusable, Clean)
/// =============================================================
class _TabSwitcher extends StatelessWidget {
  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int> onChanged;

  const _TabSwitcher({
    required this.labels,
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == currentIndex;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                onPressed: () => onChanged(i),
                style: ElevatedButton.styleFrom(
                  backgroundColor: active ? Colors.orange : Colors.white,
                  foregroundColor: active ? Colors.white : Colors.grey,
                  elevation: active ? 3 : 0,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: active ? Colors.orange : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  labels[i],
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
