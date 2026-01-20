import 'package:flutter/material.dart';

class HomeFilterTabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const HomeFilterTabs({
    super.key,
    required this.index,
    required this.onChanged,
  });

  static const _activeColor = Color(0xFFFF6A00);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        spacing: 12,
        alignment: WrapAlignment.center,
        children: [
          _TabButton(
            text: 'Semua Aplikasi',
            active: index == 0,
            onTap: () => onChanged(0),
            activeColor: _activeColor,
          ),
          _TabButton(
            text: 'Aplikasi Terbaru',
            active: index == 1,
            onTap: () => onChanged(1),
            activeColor: _activeColor,
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String text;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;

  const _TabButton({
    required this.text,
    required this.active,
    required this.onTap,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: active ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? activeColor : const Color(0xFFE0E0E0),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }
}
