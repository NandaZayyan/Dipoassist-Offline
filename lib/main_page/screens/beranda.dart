import 'dart:convert';
import 'package:dipoassist/main_page/screens/gambarinteraktif.dart';
import 'package:dipoassist/main_page/screens/phrases.dart';
import 'package:dipoassist/main_page/screens/schedules.dart';
import 'package:dipoassist/main_page/screens/create-laporan.dart'; // ✅ Tambahkan import ini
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

class _BerandaState extends State<Beranda> {
  late Future<Map<String, dynamic>?> _userFuture;
  WebSocketChannel? _channel;
  String _prediction = "Menunggu prediksi...";
  List<double> _predictionHistory = [];

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.getUser();
    _initWebSocket();
  }

  void _initWebSocket() {
    _channel = WebSocketChannel.connect(
      Uri.parse("wss://api.dipoassist.cloud"),
    );

    _channel!.stream.listen(
      (message) {
        setState(() {
          try {
            final decoded = jsonDecode(message.toString());
            _prediction =
                decoded["prediction"]?["predicted_label"] ?? "Tidak diketahui";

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
        setState(() => _prediction = "Terjadi error koneksi: $error");
      },
      onDone: () {
        setState(() => _prediction = "Koneksi WebSocket ditutup");
      },
    );
  }

  @override
  void dispose() {
    _channel?.sink.close();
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
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  // === Kartu Prediksi ===
  Widget _buildPredictionCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          color: Colors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
            Text(
              'Prediksi Kata:',
              style: GoogleFonts.rubik(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              _prediction,
              style: GoogleFonts.rubik(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === Tombol Aksi Cepat ===
  Widget _buildActionButtons(BuildContext context) {
    final actions = [
      {
        "icon": Icons.bar_chart_rounded,
        "label": "Riwayat Sinyal",
        "onTap": () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const NavigationPage(initialIndex: 1),
            ),
            (route) => false,
          );
        },
      },
      {
        "icon": Icons.tune_rounded,
        "label": "Pilih Kata / Frasa",
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PhrasesScreen()),
          );
        },
      },
      {
        "icon": Icons.image_outlined,
        "label": "Gambar Interaktif",
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GambarInteraktif()),
          );
        },
      },
      {
        "icon": Icons.schedule,
        "label": "Jadwal Terapi",
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SchedulesScreen()),
          );
        },
      },
      {
        "icon": Icons.report_problem_rounded,
        "label": "Laporkan Masalah",
        "onTap": () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TambahLaporanPage()),
          );
        },
      },
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 16,
      childAspectRatio: 0.9,
      children: actions.map((btn) {
        return GestureDetector(
          onTap: btn["onTap"] as VoidCallback,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  btn["icon"] as IconData,
                  color: const Color(0xFF00A795),
                  size: 28,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                btn["label"] as String,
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
      }).toList(),
    );
  }
}
