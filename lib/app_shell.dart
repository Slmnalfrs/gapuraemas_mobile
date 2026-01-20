import 'package:flutter/material.dart';
import 'package:gapura_emas/pages/beranda_page.dart';
import 'package:gapura_emas/pages/personalisasi_page.dart';
import 'package:gapura_emas/pages/keamanan_page.dart';
import 'package:gapura_emas/pages/riwayat_page.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/auth_store.dart'; 
import '../data/notif_store.dart'; 
import '../widgets/app_header.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/important_notification_dialog.dart'; 

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const String _kNotifSeen = 'important_notification_seen';

  final List<Widget> _pages = [
    const BerandaPage(), // Pastikan halaman ada
    const PersonalisasiPage(),
    const KeamananPage(),
    const RiwayatPage(),
  ];

  final List<String> profileOptions = const [
    'Personalisasi',
    'Keamanan',
    'Logout',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<NotifStore>().init();
      _checkAndShowPopup();
    });
  }

  Future<void> _checkAndShowPopup() async {
    final sp = await SharedPreferences.getInstance();
    final seen = sp.getBool(_kNotifSeen) ?? false;

    if (seen || !mounted) return;

    await showDialog(
      context: context,
      builder: (context) => ImportantNotificationDialog(
        onConfirm: () async {
          final navigator = Navigator.of(context);
          await sp.setBool(_kNotifSeen, true);
          if (navigator.mounted) {
            navigator.pop();
          }
        },
      ),
    );
  }

  Future<void> _logout() async {
    await context.read<AuthStore>().logout();
  }

  void _onProfileSelected(String value) {
    if (value == 'Keamanan') {
      setState(() => _index = 2);
    } else if (value == 'Personalisasi') {
      setState(() => _index = 1);
    } else if (value == 'Logout') {
      _logout();
    }
  }

  Future<void> _openProfileMenu() async {
    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    final size = overlayBox?.size ?? MediaQuery.of(context).size;

    final selected = await showMenu<String>(
      context: context,
      color: Colors.white,
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      position: RelativeRect.fromLTRB(size.width - 220, 70, 12, 0),
      items: profileOptions.map((option) {
        final icon = option == 'Keamanan'
            ? Icons.shield_rounded
            : option == 'Personalisasi'
            ? Icons.tune_rounded
            : Icons.exit_to_app;

        final iconColor = option == 'Logout' ? Colors.red : Colors.black54;
        final textColor = option == 'Logout' ? Colors.red : Colors.black87;

        return PopupMenuItem<String>(
          value: option,
          height: 44,
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Text(
                option,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    if (selected != null && mounted) {
      _onProfileSelected(selected);
    }
  }

  Future<void> _openNotifMenu() async {
    final notif = context.read<NotifStore>();

    await notif.loadLatest(4);
    await notif.markAllRead();

    if (!mounted) return;

    final overlayBox =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    final size = overlayBox?.size ?? MediaQuery.of(context).size;

    final menuItems = notif.latest.isEmpty
        ? const [
            PopupMenuItem<String>(
              enabled: false,
              height: 52,
              child: Center(child: Text('Tidak ada notifikasi baru')),
            ),
          ]
        : notif.latest.map((n) {
            final id = (n['id'] ?? '').toString();
            final title = (n['title'] ?? 'Notifikasi').toString();
            final msg = (n['message'] ?? '-').toString();

            return PopupMenuItem<String>(
              enabled: false,
              child: ListTile(
                title: Text(title),
                subtitle: Text(msg),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () async {
                    await notif.deleteById(id);
                    if (mounted) {
                      Navigator.of(context, rootNavigator: true).pop();
                    }
                  },
                ),
              ),
            );
          }).toList();

    await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(size.width - 330, 70, 12, 0),
      items: menuItems,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthStore>();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: AppHeader(
          logoPath: 'assets/images/gapura.png',
          username: auth.username,
          onTapNotif: _openNotifMenu,
          onTapProfile: _openProfileMenu,
        ),
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onChanged: (i) {
          if (mounted) {
            setState(() => _index = i);
          }
        },
      ),
    );
  }
}
