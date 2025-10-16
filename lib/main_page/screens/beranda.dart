import 'dart:convert';
import 'package:dipoassist/main_page/screens/gambarinteraktif.dart';
import 'package:dipoassist/main_page/screens/phrases.dart';
import 'package:dipoassist/main_page/screens/schedules.dart';
import 'package:dipoassist/main_page/screens/create_laporan.dart';
import 'package:dipoassist/main_page/widget/navigation.dart';
import 'package:dipoassist/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:fl_chart/fl_chart.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> with SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>?> _userFuture;
  WebSocketChannel? _channel;
  String _prediction = "Menunggu prediksi...";
  List<double> _predictionHistory = [];
  bool _isConnected = false; // 🔹 status koneksi websocket

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.getUser();
    _initWebSocket();

    // 🔹 animasi pulse
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  void _initWebSocket() async {
    try {
      final uri = Uri.parse("wss://api.dipoassist.cloud");
      final socket = WebSocketChannel.connect(uri);

      setState(() {
        _channel = socket;
        _isConnected = true;
        _prediction = "Menunggu prediksi..."; // ✅ reset ketika tersambung
      });

      socket.stream.listen(
        (message) {
          if (!mounted) return;
          setState(() {
            try {
              final decoded = jsonDecode(message.toString());
              _prediction =
                  decoded["prediction"]?["predicted_label"] ??
                  "Tidak diketahui";

              final features = decoded["data"]?["features"];
              if (features is List) {
                _predictionHistory = features
                    .map((e) => double.tryParse(e.toString()) ?? 0.0)
                    .take(50)
                    .toList();
              }
            } catch (e) {
              _prediction = "Error parsing data: $e";
            }
          });
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _isConnected = false;
            _prediction = "Terjadi error koneksi: $error";
          });
        },
        onDone: () {
          if (!mounted) return;
          setState(() {
            _isConnected = false;
            _prediction = "Koneksi WebSocket ditutup. Menghubungkan ulang...";
          });
          Future.delayed(const Duration(seconds: 5), () {
            if (mounted) _initWebSocket();
          });
        },
      );
    } catch (e) {
      setState(() {
        _isConnected = false;
        _prediction = "Gagal terhubung ke server: $e";
      });
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) _initWebSocket();
      });
    }
  }

  @override
  void dispose() {
    _channel?.sink.close();
    _pulseController.dispose();
    super.dispose();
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
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<Map<String, dynamic>?>(
                    future: _userFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      final name = snapshot.data?["name"] ?? "User";
                      return _buildHeader(name);
                    },
                  ),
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

  // === Header ===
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
                'Selamat datang,',
                style: GoogleFonts.rubik(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              Text(
                name,
                style: GoogleFonts.rubik(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 28),
            onPressed: () {
              if (NavigationPage.navKey.currentState != null) {
                NavigationPage.navKey.currentState!.changeTab(2);
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NavigationPage(
                      key: NavigationPage.navKey,
                      initialIndex: 2,
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // === Kartu Prediksi dengan Status Koneksi ===
  Widget _buildPredictionCard() {
    String statusText;
    Color statusColor;
    IconData statusIcon;

    if (_isConnected) {
      statusText = "Terhubung";
      statusColor = Colors.green;
      statusIcon = Icons.wifi_rounded;
    } else if (_prediction.contains("Menghubungkan") ||
        _prediction.contains("Gagal")) {
      statusText = "Menghubungkan ulang...";
      statusColor = Colors.orange;
      statusIcon = Icons.wifi_tethering_error_rounded;
    } else {
      statusText = "Terputus";
      statusColor = Colors.red;
      statusIcon = Icons.wifi_off_rounded;
    }

    return Card(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: Colors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔹 Status koneksi (banner atas)
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(statusIcon, color: statusColor, size: 18),
                  const SizedBox(width: 8),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 400),
                    style: GoogleFonts.rubik(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                    child: Text(statusText),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔹 Grafik real-time
            SizedBox(
              height: 150,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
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
                        _predictionHistory.length,
                        (index) =>
                            FlSpot(index.toDouble(), _predictionHistory[index]),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 🔹 Prediksi Kata
            Text(
              'Prediksi Kata:',
              style: GoogleFonts.rubik(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 400),
              style: GoogleFonts.rubik(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              child: Text(_prediction),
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
        "icon": Icons.report_problem_rounded,
        "label": "Laporkan Masalah",
        "onTap": () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TambahLaporanPage()),
        ),
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: actions.map((btn) {
          return Expanded(
            child: _buildActionButton(
              icon: btn["icon"] as IconData,
              label: btn["label"] as String,
              onTap: btn["onTap"] as VoidCallback,
            ),
          );
        }).toList(),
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: const Color(0xFF00A795), size: 26),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.rubik(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
