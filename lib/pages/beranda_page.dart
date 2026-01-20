import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/apps_data.dart';
import '../models/app_item.dart';
import '../widgets/app_card.dart';
import '../widgets/app_launch_popup.dart';
import '../widgets/home_filter_tabs.dart';
import '../widgets/home_hero.dart';
import '../widgets/home_search.dart';
import '../widgets/home_banner_slider.dart';
import '../data/riwayat_store.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  int tabIndex = 0;
  String keyword = '';

  // Cache "terakhir dibuka"
  final Map<String, DateTime> _lastOpened = {};

  @override
  void initState() {
    super.initState();
    _loadLastOpened();
  }

  // ================= LAST OPENED =================

  String _spKey(String appId) => 'last_opened_$appId';

  Future<void> _loadLastOpened() async {
    final sp = await SharedPreferences.getInstance();
    final Map<String, DateTime> temp = {};

    for (final app in AppsData.all) {
      final millis = sp.getInt(_spKey(app.id));
      if (millis != null) {
        temp[app.id] = DateTime.fromMillisecondsSinceEpoch(millis);
      }
    }

    if (!mounted) return;
    setState(() {
      _lastOpened
        ..clear()
        ..addAll(temp);
    });
  }

  Future<DateTime> _markOpened(String appId) async {
    final now = DateTime.now();
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(_spKey(appId), now.millisecondsSinceEpoch);

    if (mounted) {
      setState(() => _lastOpened[appId] = now);
    }

    return now;
  }

  // ================= FORMAT =================

  String _formatBeranda(DateTime dt) {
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

    return '${dt.day} ${months[dt.month - 1]} ${dt.year}\n'
        '${two(dt.hour)}:${two(dt.minute)}';
  }

  String _subtitleFor(AppItem item) {
    final dt = _lastOpened[item.id];
    if (dt == null) return 'Belum pernah dibuka';
    return _formatBeranda(dt);
  }

  // ================= LAUNCH =================

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final riwayatStore = context.read<RiwayatStore>();
    final width = MediaQuery.of(context).size.width;

    final crossAxisCount = width >= 900
        ? 4
        : width >= 600
        ? 3
        : 2;

    final filtered = AppsData.all.where((a) {
      final k = keyword.trim().toLowerCase();
      if (k.isEmpty) return true;

      return a.name.toLowerCase().contains(k) ||
          a.description.toLowerCase().contains(k);
    }).toList();

    // Jika tab "Aplikasi Terbaru", filter hanya yang isNew == true
    if (tabIndex == 1) {
      filtered.removeWhere((a) => !a.isNew);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const HomeHero(),
            const SizedBox(height: 16),
            const HomeBannerSlider(),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HomeSearch(onChanged: (v) => setState(() => keyword = v)),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HomeFilterTabs(
                index: tabIndex,
                onChanged: (i) => setState(() => tabIndex = i),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemBuilder: (context, i) {
                  final item = filtered[i];

                  return AppCard(
                    item: item,
                    subtitle: _subtitleFor(item),
                    onTap: () {
                      AppLaunchPopup.show(
                        context,
                        data: AppPopupData(
                          logoAsset: item.logoAsset,
                          name: item.name,
                          description: item.description,
                          url: item.url,
                        ),
                        onOpen: () async {
                          final openedAt = await _markOpened(item.id);

                          await riwayatStore.add(
                            title: 'Login ${item.name}',
                            occurredAt: openedAt,
                            ip: '127.0.0.1',
                            userAgent: 'Mozilla/5.0',
                            location: 'Lokasi tidak terdeteksi.',
                          );

                          await _launchURL(item.url);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
