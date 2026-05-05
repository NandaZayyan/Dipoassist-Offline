import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_tts/flutter_tts.dart';

class GambarInteraktif extends StatefulWidget {
  const GambarInteraktif({super.key});

  @override
  State<GambarInteraktif> createState() => _GambarInteraktifState();
}

class _GambarInteraktifState extends State<GambarInteraktif> {
  final FlutterTts _flutterTts = FlutterTts();

  bool _isLoading = true;
  bool _ttsReady = false;
  bool _isSpeaking = false;

  final List<InteractiveImage> _images = const [
    InteractiveImage(
      id: "1",
      title: "Makan",
      imageAsset: "assets/images/gambar interaktif/Makan.png",
    ),
    InteractiveImage(
      id: "2",
      title: "Minum",
      imageAsset: "assets/images/gambar interaktif/Minum.png",
    ),
    InteractiveImage(
      id: "3",
      title: "Tidur",
      imageAsset: "assets/images/gambar interaktif/Tidur.png",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadOfflineImages();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initTTS();
    });
  }

  Future<void> _loadOfflineImages() async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _initTTS() async {
    try {
      await _flutterTts.setLanguage("id-ID");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.45);
      await _flutterTts.awaitSpeakCompletion(true);

      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      _flutterTts.setCancelHandler(() {
        _isSpeaking = false;
      });

      _flutterTts.setErrorHandler((message) {
        debugPrint("TTS error: $message");
        _isSpeaking = false;
      });

      if (!mounted) return;

      setState(() {
        _ttsReady = true;
      });
    } catch (e) {
      debugPrint("TTS init failed: $e");

      if (!mounted) return;

      setState(() {
        _ttsReady = false;
      });
    }
  }

  Future<void> _speakText(String text) async {
    if (!_ttsReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "TTS belum aktif di perangkat",
            style: GoogleFonts.rubik(color: Colors.white),
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      if (_isSpeaking) {
        await _flutterTts.stop();
        _isSpeaking = false;
      }

      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint("TTS speak failed: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Gagal memutar suara",
            style: GoogleFonts.rubik(color: Colors.white),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _onImageTap(InteractiveImage item) {
    _speakText(item.title);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Anda memilih: ${item.title}",
          style: GoogleFonts.rubik(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF00A795),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _buildInteractiveCard(InteractiveImage item) {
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
          const SizedBox(height: 12),

          Text(
            item.title,
            style: GoogleFonts.rubik(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GestureDetector(
              onTap: () => _onImageTap(item),
              child: Image.asset(
                item.imageAsset,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 220,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 220,
                    width: double.infinity,
                    color: Colors.grey.shade100,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.broken_image,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Gambar tidak ditemukan",
                          style: GoogleFonts.rubik(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            "Tap gambar untuk memilih ${item.title}",
            style: GoogleFonts.rubik(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _flutterTts.stop();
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
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey,
                    width: 0.3,
                  ),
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

                  const SizedBox(width: 24),
                ],
              ),
            ),

            const SizedBox(height: 20),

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

            const SizedBox(height: 8),

            Center(
              child: Text(
                _ttsReady ? "Suara aktif" : "TTS belum aktif",
                style: GoogleFonts.rubik(
                  fontSize: 12,
                  color: _ttsReady
                      ? const Color(0xFF00A795)
                      : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF00A795),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _images.length,
                      itemBuilder: (context, index) {
                        return _buildInteractiveCard(_images[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class InteractiveImage {
  final String id;
  final String title;
  final String imageAsset;

  const InteractiveImage({
    required this.id,
    required this.title,
    required this.imageAsset,
  });
}