import 'package:dipoassist/main_page/screens/phrases.dart';
import 'package:dipoassist/main_page/screens/riwayat.dart';
import 'package:dipoassist/main_page/widget/navigation.dart';
import 'package:dipoassist/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  late Future<Map<String, dynamic>?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.getUser();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Latar belakang hijau bagian atas
          Container(
            height: screenHeight * 0.25,
            decoration: const BoxDecoration(
              color: Color(0xFF00A795),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Header Kustom ---
                    FutureBuilder<Map<String, dynamic>?>(
                      future: _userFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          );
                        }

                        if (!snapshot.hasData) {
                          return _buildCustomHeader(name: "User");
                        }

                        final user = snapshot.data!;
                        final name = user["name"] ?? "User";
                        return _buildCustomHeader(name: name);
                      },
                    ),
                    const SizedBox(height: 20),

                    // --- Kartu Prediksi Utama ---
                    _buildPredictionCard(),
                    const SizedBox(height: 30),

                    // --- Tombol Aksi Cepat ---
                    _buildActionButtons(context),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Header custom (dynamic name)
  Widget _buildCustomHeader({required String name}) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat Datang,',
                style: GoogleFonts.rubik(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Text(
                name,
                style: GoogleFonts.rubik(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 28),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const NavigationPage(initialIndex: 3),
                ),
                (route) => false, // hapus semua route sebelumnya
              );
            },
          ),
        ],
      ),
    );
  }

  // Kartu Prediksi
  Widget _buildPredictionCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24.0),
          width: double.infinity,
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.show_chart_rounded,
                size: 80,
                color: const Color(0xFF00A795).withOpacity(0.5),
              ),
              const SizedBox(height: 12),
              Text(
                'Prediksi Kata:',
                style: GoogleFonts.rubik(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                'Panggil Dokter',
                style: GoogleFonts.rubik(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tombol Aksi Cepat
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(
          icon: Icons.bar_chart_rounded,
          label: 'Riwayat Sinyal',
          onTap: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => const NavigationPage(initialIndex: 1),
              ),
              (route) => false, // hapus semua route sebelumnya
            );
          },
        ),

        _buildActionButton(
          icon: Icons.warning_amber_rounded,
          label: 'Laporkan Masalah',
          onTap: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => const NavigationPage(initialIndex: 2),
              ),
              (route) => false, // hapus semua route sebelumnya
            );
          },
        ),
        _buildActionButton(
          icon: Icons.tune_rounded,
          label: 'Pilih Kata / Frasa',
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const PhrasesScreen()));
          },
        ),
      ],
    );
  }

  // Widget tombol aksi dengan Builder agar context jelas
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: onTap,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFF00A795), size: 28),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.rubik(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
