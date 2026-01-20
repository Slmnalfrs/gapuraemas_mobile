import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../data/notif_store.dart';

class AppHeader extends StatelessWidget {
  final VoidCallback? onTapNotif;
  final VoidCallback? onTapProfile;
  final String? logoPath;
  final String? username;

  const AppHeader({
    super.key,
    this.onTapNotif,
    this.onTapProfile,
    this.logoPath,
    this.username,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = _formatUsername(username);

    return SafeArea(
      bottom: false,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Color(0xFFEDEDED), width: 1),
          ),
        ),
        child: Row(
          children: [
            _Logo(logoPath: logoPath),
            const SizedBox(width: 10),

            // BRAND + USER
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _BrandTitle(),
                  if (displayName.isNotEmpty)
                    Text(
                      'Selamat datang, $displayName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),

            // 🔔 NOTIF
            Consumer<NotifStore>(
              builder: (context, notif, _) {
                final showDot = notif.unreadCount > 0;

                return Tooltip(
                  message: 'Notifikasi',
                  child: InkWell(
                    onTap: onTapNotif,
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            size: 26,
                            color: AppColors.textDark,
                          ),
                          if (showDot)
                            Positioned(
                              right: 10,
                              top: 10,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(width: 4),

            // 👤 PROFILE
            Tooltip(
              message: 'Profil',
              child: InkWell(
                onTap: onTapProfile,
                borderRadius: BorderRadius.circular(22),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.account_circle_outlined,
                    size: 28,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatUsername(String? value) {
    if (value == null || value.trim().isEmpty) return '';
    if (value.contains('@')) {
      return value.split('@').first;
    }
    return value;
  }
}

// ================= SUB WIDGET =================

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'GAPURA',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: AppColors.textDark,
          ),
        ),
        Text(
          'EMAS',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: AppColors.orange,
          ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  final String? logoPath;
  const _Logo({required this.logoPath});

  @override
  Widget build(BuildContext context) {
    final hasLogo = logoPath != null && logoPath!.isNotEmpty;

    return SizedBox(
      width: 40,
      height: 40,
      child: hasLogo
          ? ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                logoPath!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              ),
            )
          : _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: const Icon(Icons.image_outlined, size: 18, color: Colors.grey),
    );
  }
}
