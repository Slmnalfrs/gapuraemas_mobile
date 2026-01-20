import 'package:flutter/material.dart';

class HomeBannerSlider extends StatelessWidget {
  const HomeBannerSlider({super.key});

  static const _bannerHeight = 110.0;
  static const _radius = 16.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bannerWidth = width * 0.82;

    return SizedBox(
      height: _bannerHeight,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(left: 16),
        children: [
          _bannerItem(
            context,
            width: bannerWidth,
            asset: 'assets/images/banner1.png',
          ),
          _bannerItem(
            context,
            width: bannerWidth,
            asset: 'assets/images/banner2.png',
          ),
          _bannerItem(
            context,
            width: bannerWidth,
            asset: 'assets/images/banner3.png',
          ),
        ],
      ),
    );
  }

  Widget _bannerItem(
    BuildContext context, {
    required double width,
    required String asset,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(_radius),
        onTap: () {
          // 🔒 DISENGAJA DIKOSONGKAN
          // Siap untuk navigasi / popup / URL di masa depan
        },
        child: Container(
          width: width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            color: const Color(0xFFF5F5F5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_radius),
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 32,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
