import 'dart:async';
import 'dart:math';

import 'package:dipoassist/main_page/screens/gambarinteraktif.dart';
import 'package:dipoassist/main_page/screens/phrases.dart';
import 'package:dipoassist/main_page/screens/report.dart';
import 'package:dipoassist/main_page/screens/schedules.dart';
import 'package:dipoassist/main_page/widget/navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_tts/flutter_tts.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final FlutterTts _flutterTts = FlutterTts();
  final Random _random = Random();

  Timer? _signalTimer;

  static const String _dummyPrediction = "Dingin";
  static const int _maxSignalPoints = 50;
  static const Duration _signalUpdateInterval = Duration(seconds: 5);

  String _userName = "Nanda";
  String _prediction = _dummyPrediction;

  bool _isConnected = true;
  bool _isMuted = false;
  bool _ttsReady = false;
  bool _isSpeaking = false;

  List<double> _signalHistory = [];

  @override
  void initState() {
    super.initState();

    _loadUserName();
    _generateInitialSignal();
    _startRandomSignal();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initTTS();
    });
  }

  Future<void> _loadUserName() async {
    final storedName = await _storage.read(key: "user_name");

    if (!mounted) return;

    setState(() {
      _userName = storedName ?? "Nanda";
    });
  }

  void _generateInitialSignal() {
    _signalHistory = List.generate(_maxSignalPoints, (_) {
      return 40 + _random.nextDouble() * 40;
    });
  }

  void _startRandomSignal() {
    _signalTimer?.cancel();

    _signalTimer = Timer.periodic(_signalUpdateInterval, (_) {
      if (!mounted) return;

      setState(() {
        _isConnected = true;
        _prediction = _dummyPrediction;

        final nextValue = 40 + _random.nextDouble() * 40;
        _signalHistory.add(nextValue);

        if (_signalHistory.length > _maxSignalPoints) {
          _signalHistory.removeAt(0);
        }
      });

      _speakPrediction();
    });
  }

  Future<void> _initTTS() async {
    try {
      await _flutterTts.setLanguage("id-ID");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.4);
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

      await Future.delayed(const Duration(milliseconds: 700));

      if (!mounted) return;

      setState(() {
        _ttsReady = true;
      });
    } catch (e) {
      debugPrint("TTS init failed: $e");

      if (!mounted) return;

      setState(() {
        _ttsReady = false;
        _isMuted = true;
      });
    }
  }

  Future<void> _speakPrediction() async {
    if (!mounted) return;
    if (!_ttsReady) return;
    if (_isMuted) return;
    if (_isSpeaking) return;

    try {
      _isSpeaking = true;

      final result = await _flutterTts.speak(_dummyPrediction);

      if (result == 0) {
        debugPrint("TTS speak gagal dijalankan");
      }
    } catch (e) {
      debugPrint("TTS speak failed: $e");
    } finally {
      _isSpeaking = false;
    }
  }

  Future<void> _safeStopTTS() async {
    if (!_ttsReady) return;

    try {
      await _flutterTts.stop();
    } catch (e) {
      debugPrint("TTS stop failed: $e");
    } finally {
      _isSpeaking = false;
    }
  }

  Future<void> _toggleMute() async {
    setState(() {
      _isMuted = !_isMuted;
    });

    if (_isMuted) {
      await _safeStopTTS();
    } else {
      await _speakPrediction();
    }
  }

  @override
  void dispose() {
    _signalTimer?.cancel();
    unawaited(_safeStopTTS());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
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
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(_userName),
                  const SizedBox(height: 20),
                  _buildPredictionCard(),
                  const SizedBox(height: 30),
                  _buildActionButtons(context),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String name) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Selamat datang,",
                style: GoogleFonts.rubik(
                  fontSize: 16,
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
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const NavigationPage(initialIndex: 2),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard() {
    final String statusText = _isConnected ? "Terhubung" : "Terputus";
    final Color statusColor = _isConnected ? Colors.green : Colors.red;
    final IconData statusIcon =
        _isConnected ? Icons.wifi_rounded : Icons.wifi_off_rounded;

    return Card(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(statusIcon, color: statusColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    statusText,
                    style: GoogleFonts.rubik(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 150,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 100,
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: const Color(0xFF00A795),
                      barWidth: 3,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(0xFF00A795).withOpacity(0.2),
                      ),
                      spots: List.generate(
                        _signalHistory.length,
                        (index) {
                          return FlSpot(
                            index.toDouble(),
                            _signalHistory[index],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Prediksi Kata:",
              style: GoogleFonts.rubik(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              _prediction,
              style: GoogleFonts.rubik(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 20),

            GestureDetector(
              onTap: _toggleMute,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 18,
                ),
                decoration: BoxDecoration(
                  color: _isMuted
                      ? Colors.red.withOpacity(0.15)
                      : Colors.green.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isMuted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: _isMuted ? Colors.red : Colors.green,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isMuted ? "Suara Dimatikan" : "Suara Aktif",
                      style: GoogleFonts.rubik(
                        fontSize: 14,
                        color: _isMuted ? Colors.red : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (!_ttsReady)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  "TTS belum aktif di perangkat",
                  style: GoogleFonts.rubik(
                    fontSize: 12,
                    color: Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final actions = [
      {
        "icon": Icons.tune_rounded,
        "label": "Pilih Kata / Frasa",
        "onTap": () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PhrasesScreen()),
            ),
      },
      {
        "icon": Icons.image_outlined,
        "label": "Gambar Interaktif",
        "onTap": () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const GambarInteraktif()),
            ),
      },
      {
        "icon": Icons.schedule,
        "label": "Jadwal Terapi",
        "onTap": () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SchedulesScreen()),
            ),
      },
      {
        "icon": Icons.assignment_add,
        "label": "Laporan Perkembangan",
        "onTap": () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportsPage()),
            ),
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: actions.take(3).map((button) {
              return Expanded(
                child: _buildActionButton(
                  icon: button["icon"] as IconData,
                  label: button["label"] as String,
                  onTap: button["onTap"] as VoidCallback,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width / 3,
              child: _buildActionButton(
                icon: actions[3]["icon"] as IconData,
                label: actions[3]["label"] as String,
                onTap: actions[3]["onTap"] as VoidCallback,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: const Color(0xFF00A795),
                size: 24,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.rubik(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}