import 'package:flutter/material.dart';

class HomeSearch extends StatefulWidget {
  final ValueChanged<String> onChanged;

  const HomeSearch({super.key, required this.onChanged});

  @override
  State<HomeSearch> createState() => _HomeSearchState();
}

class _HomeSearchState extends State<HomeSearch> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;
    final hasText = _controller.text.isNotEmpty;

    return Container(
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isFocused ? const Color(0xFFFF6A00) : const Color(0xFFE0E0E0),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 20, color: Color(0xFF9E9E9E)),
          const SizedBox(width: 8),

          // ================= INPUT =================
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: (v) {
                setState(() {});
                widget.onChanged(v);
              },
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              decoration: const InputDecoration(
                hintText: 'Cari aplikasi',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFB0B0B0),
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),

          // ================= CLEAR =================
          if (hasText)
            InkWell(
              onTap: () {
                _controller.clear();
                widget.onChanged('');
                setState(() {});
              },
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Color(0xFF9E9E9E),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
