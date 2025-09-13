import 'package:flutter/material.dart';

class LandingPage3 extends StatelessWidget {
  const LandingPage3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Gambar
              SizedBox(
                height: 250, // batas tinggi maksimal
                child: Image.asset(
                  "assets/images/landing/landing-3.png",
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                "Solusi Portabel & Mudah Digunakan",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Komunikasi lebih mudah, teknologi AI & IoT canggih, pemantauan real-time.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
