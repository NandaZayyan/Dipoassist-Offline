import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_sound/public/flutter_sound_player.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class GambarInteraktif extends StatefulWidget {
  const GambarInteraktif({super.key});

  @override
  State<GambarInteraktif> createState() => _GambarInteraktifState();
}

class _GambarInteraktifState extends State<GambarInteraktif> {
  final FlutterSoundPlayer _player = FlutterSoundPlayer();
  final _storage = const FlutterSecureStorage();

  bool _isPlayerReady = false;
  bool _isLoading = true;
  String? _error;
  List<InteractiveImage> _images = [];

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _fetchInteractiveImages();
  }

  Future<void> _initPlayer() async {
    await _player.openPlayer();
    setState(() => _isPlayerReady = true);
  }

  Future<void> _fetchInteractiveImages() async {
    try {
      final token = await _storage.read(key: "auth_token");
      if (token == null) {
        setState(() {
          _error = "Token tidak ditemukan. Silakan login ulang.";
          _isLoading = false;
        });
        return;
      }

      final res = await http.get(
        Uri.parse("https://api.dipoassist.cloud/api/interactive-images"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List<dynamic> list = data["data"];

        setState(() {
          _images = list.map((e) => InteractiveImage.fromJson(e)).toList();
          _isLoading = false;
        });
      } else {
        final data = jsonDecode(res.body);
        setState(() {
          _error = data["meta"]?["message"] ?? "Gagal memuat data.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Terjadi kesalahan: $e";
        _isLoading = false;
      });
    }
  }

  /// 🔹 Fungsi play suara (sementara pakai dummy)
  Future<void> _playDummySound() async {
    if (!_isPlayerReady) return;

    try {
      if (_player.isPlaying) await _player.stopPlayer();

      final filePath = await _loadAssetToFile(
        "assets/sound/saya ingin minum.mp3",
      );
      await _player.startPlayer(fromURI: filePath, codec: Codec.mp3);
    } catch (e) {
      debugPrint("❌ Gagal memutar suara: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memutar suara: $e")));
    }
  }

  Future<String> _loadAssetToFile(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final tempDir = await getTemporaryDirectory();
    final file = File("${tempDir.path}/${assetPath.split('/').last}");
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    return file.path;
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

            // 🔹 Konten utama
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF00A795),
                      ),
                    )
                  : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: GoogleFonts.rubik(color: Colors.red),
                      ),
                    )
                  : _images.isEmpty
                  ? Center(
                      child: Text(
                        "Belum ada gambar interaktif",
                        style: GoogleFonts.rubik(color: Colors.grey[600]),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _images.length,
                      itemBuilder: (context, index) {
                        final item = _images[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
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
                                item.title,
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
                                    _playDummySound(); // nanti bisa diganti dengan sound dari API
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Memutar suara: ${item.title}",
                                          style: GoogleFonts.rubik(),
                                        ),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  child: Image.network(
                                    item.imageUrl,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    loadingBuilder: (context, child, progress) {
                                      if (progress == null) return child;
                                      return const SizedBox(
                                        height: 180,
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stack) =>
                                        const Icon(
                                          Icons.broken_image,
                                          size: 100,
                                          color: Colors.grey,
                                        ),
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

/// 🧩 Model data interaktif
class InteractiveImage {
  final String id;
  final String title;
  final String imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  InteractiveImage({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InteractiveImage.fromJson(Map<String, dynamic> json) {
    return InteractiveImage(
      id: json["id"] ?? "",
      title: json["title"] ?? "",
      imageUrl: json["image_url"] ?? "",
      createdAt: DateTime.tryParse(json["created_at"] ?? "") ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? "") ?? DateTime.now(),
    );
  }
}
