import 'package:flutter/material.dart';

class LandingPage2 extends StatelessWidget {
  const LandingPage2({super.key});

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
                  "assets/images/landing/landing-2.png",
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                "Solusi Komunikasi Penderita Stroke",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "DipoAssist adalah aplikasi komunikasi berbasis AI yang dirancang untuk membantu penyintas stroke berkomunikasi dengan mudah melalui teks dan suara.",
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
