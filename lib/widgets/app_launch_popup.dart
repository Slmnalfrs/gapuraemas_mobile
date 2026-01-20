import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppPopupData {
  final String logoAsset;
  final String name;
  final String description;
  final String url; // Menambahkan URL

  const AppPopupData({
    required this.logoAsset,
    required this.name,
    required this.description,
    required this.url, // Parameter untuk URL
  });
}

class AppLaunchPopup {
  static Future<void> show(
    BuildContext context, {
    required AppPopupData data,
    required VoidCallback onOpen,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true, // tap area luar untuk tutup
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),
          child: _PopupCard(
            data: data,
            onOpen: () {
              Navigator.pop(ctx);
              onOpen(); // Menjalankan aksi untuk membuka URL
            },
            onClose: () => Navigator.pop(ctx),
          ),
        );
      },
    );
  }
}

class _PopupCard extends StatelessWidget {
  final AppPopupData data;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  const _PopupCard({
    required this.data,
    required this.onOpen,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),

              // Logo
              SizedBox(
                height: 84,
                width: 84,
                child: Image.asset(data.logoAsset, fit: BoxFit.contain),
              ),

              const SizedBox(height: 10),

              // Nama (bold, uppercase sesuai desain)
              Text(
                data.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  letterSpacing: 0.6,
                ),
              ),

              const SizedBox(height: 8),

              // Deskripsi (abu-abu, center)
              Text(
                data.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.8,
                  height: 1.35,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 16),

              // Tombol BUKA full width
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: onOpen,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'BUKA',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Close (X) di kanan atas
        Positioned(
          top: 6,
          right: 6,
          child: IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
            color: Colors.black54,
            splashRadius: 18,
          ),
        ),
      ],
    );
  }
}
