import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_sound/public/flutter_sound_player.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';

class GambarInteraktif extends StatefulWidget {
  const GambarInteraktif({super.key});

  @override
  State<GambarInteraktif> createState() => _GambarInteraktifState();
}

class _GambarInteraktifState extends State<GambarInteraktif> {
  final FlutterSoundPlayer _player = FlutterSoundPlayer();
  bool _isPlayerReady = false;

  // 🔹 Daftar aktivitas dan file suaranya
  final List<Map<String, String>> aktivitasList = const [
    {
      "judul": "MAKAN",
      "gambar": "assets/images/gambar interaktif/makan.png",
      "suara": "assets/sound/Saya ingin makan.mp3",
    },
    {
      "judul": "MANDI",
      "gambar": "assets/images/gambar interaktif/mandi.png",
      "suara": "assets/sound/saya ingin mandi.mp3",
    },
    {
      "judul": "MINUM",
      "gambar": "assets/images/gambar interaktif/minum.png",
      "suara": "assets/sound/saya ingin minum.mp3",
    },
    {
      "judul": "TIDUR",
      "gambar": "assets/images/gambar interaktif/tidur.png",
      "suara": "assets/sound/saya ingin tidur.mp3",
    },
    {
      "judul": "TOILET",
      "gambar": "assets/images/gambar interaktif/toilet.png",
      "suara": "assets/sound/tolong antarkan saya ke toilet.mp3",
    },
  ];

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    await _player.openPlayer();
    setState(() => _isPlayerReady = true);
  }

  // 🔹 Menyalin asset ke file sementara agar bisa diputar
  Future<String> _loadAssetToFile(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final tempDir = await getTemporaryDirectory();
    final file = File("${tempDir.path}/${assetPath.split('/').last}");
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    return file.path;
  }

  // 🔹 Memutar file mp3 dari assets
  Future<void> _playSound(String assetPath) async {
    if (!_isPlayerReady) return;

    try {
      if (_player.isPlaying) await _player.stopPlayer();

      final filePath = await _loadAssetToFile(assetPath);
      await _player.startPlayer(fromURI: filePath, codec: Codec.mp3);
    } catch (e) {
      debugPrint("❌ Gagal memutar suara: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memutar suara: $e")));
    }
  }

  @override
  void dispose() {
    _player.closePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                    "Gambar Interaktif",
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

            const SizedBox(height: 20),

            // 🔹 Deskripsi
            Center(
              child: Column(
                children: [
                  Text(
                    "Pilih gambar sesuai dengan kegiatan",
                    style: GoogleFonts.rubik(
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "yang akan anda lakukan",
                    style: GoogleFonts.rubik(
                      fontSize: 15,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Daftar gambar interaktif
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: aktivitasList.length,
                itemBuilder: (context, index) {
                  final item = aktivitasList[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          item["judul"]!,
                          style: GoogleFonts.rubik(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: GestureDetector(
                            onTap: () {
                              _playSound(item["suara"]!);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Memutar suara: ${item["judul"]}",
                                    style: GoogleFonts.rubik(),
                                  ),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            child: Image.asset(
                              item["gambar"]!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
