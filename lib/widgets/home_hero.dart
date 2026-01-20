import 'package:flutter/material.dart';

class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 255, 255, 255), // Oranye terang
            Color.fromARGB(255, 252, 142, 52), // Oranye gelap
          ],
          begin: Alignment.centerLeft,  
          end: Alignment.centerRight, 
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          // Text kiri
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Satu Akses',
                  style: TextStyle(
                    fontSize: 22,  
                    fontWeight: FontWeight.w800,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Untuk semua layanan digital Kabupaten Pasuruan. Nikmati kemudahan akses layanan dan informasi dalam satu portal terpadu.',
                  style: TextStyle(
                    fontSize: 13, 
                    height: 1.35,
                    color: Color.fromARGB(255, 43, 42, 42),
                  ),
                ),
              ],
            ),
          ),

          // Logo kanan
          Container(
            width: 120, 
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25), 
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(10),
            child: Image.asset(
              'assets/images/pasuruan.png', 
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
