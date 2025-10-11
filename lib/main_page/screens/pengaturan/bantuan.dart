import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BantuanPage extends StatelessWidget {
  const BantuanPage({super.key});

  final List<Map<String, String>> bantuanItems = const [
    {
      "title": "Tentang DipoAssist",
      "content":
          "DipoAssist adalah aplikasi khusus untuk pengguna memantau komunikasi pasien stroke secara real-time, mempermudah perawatan, dan mencatat progres pasien.",
    },
    {
      "title": "Cara Menggunakan Aplikasi",
      "content":
          "1. Login menggunakan akun yang terdaftar.\n2. Pilih pasien yang ingin dipantau.\n3. Catat komunikasi atau aktivitas pasien.\n4. Gunakan fitur reminder untuk jadwal perawatan.",
    },
    {
      "title": "Fitur Utama",
      "content":
          "• Pantau komunikasi pasien stroke.\n• Reminder perawatan.\n• Catatan aktivitas harian.\n• Notifikasi real-time.",
    },
    {
      "title": "Kontak Bantuan",
      "content":
          "Jika mengalami kendala, hubungi tim support kami melalui email: support@dipoassist.com atau telepon: +62 812-3456-7890.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ===== Header =====
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey, width: 0.3),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "Pusat Bantuan Aplikasi",
                    style: GoogleFonts.rubik(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // ===== Body =====
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: ListView.builder(
                  itemCount: bantuanItems.length,
                  itemBuilder: (context, index) {
                    final item = bantuanItems[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(
                        vertical: 18,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade200,
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item["title"]!,
                            style: GoogleFonts.rubik(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item["content"]!,
                            style: GoogleFonts.rubik(
                              fontSize: 14,
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
