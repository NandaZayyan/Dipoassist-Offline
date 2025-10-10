import 'dart:convert';
import 'package:dipoassist/main_page/screens/phrases.dart';
import 'package:dipoassist/main_page/screens/schedules.dart';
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

  /// simpan data numerik untuk grafik
  List<double> _predictionHistory = [];

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.getUser();

    _channel = WebSocketChannel.connect(
      Uri.parse("wss://api.dipoassist.cloud"),
    );

    // listen data dari server
    _channel!.stream.listen(
      (message) {
        setState(() {
          try {
            final decoded = jsonDecode(message.toString());

            _prediction =
                decoded["prediction"]?["predicted_label"] ?? "Tidak diketahui";

            // === Ambil features untuk grafik ===
            final features = decoded["data"]?["features"];
            if (features is List) {
              _predictionHistory = features
                  .map((e) => double.tryParse(e.toString()) ?? 0.0)
                  .take(50) // maksimal 50 titik biar ringan
                  .toList();
            }
          } catch (e) {
            _prediction = "Error parsing data: $e";
          }
        });
      },
      onError: (error) {
        setState(() {
          _prediction = "Terjadi error koneksi: $error";
        });
      },
      onDone: () {
        setState(() {
          _prediction = "Koneksi WebSocket ditutup";
        });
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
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

                    // Kartu Prediksi
                    _buildPredictionCard(),
                    const SizedBox(height: 30),

                    // Tombol aksi cepat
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

  // Header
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
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  // --- Kartu Prediksi realtime ---
  Widget _buildPredictionCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
          width: double.infinity,
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // === Grafik Line Chart ===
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
                          (index) => FlSpot(
                            index.toDouble(),
                            _predictionHistory[index],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // === Teks prediksi ===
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
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final actionButtons = [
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
        "icon": Icons.warning_amber_rounded,
        "label": "Laporkan Masalah",
        "onTap": () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const NavigationPage(initialIndex: 2),
            ),
            (route) => false,
          );
        },
      },
      {
        "icon": Icons.tune_rounded,
        "label": "Pilih Kata / Frasa",
        "onTap": () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PhrasesScreen()));
        },
      },
      {
        "icon": Icons.image_outlined,
        "label": "Gambar Interaktif",
        "onTap": () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Gambar Interaktif"),
              content: SizedBox(
                height: 200,
                child: Center(
                  child: Text(
                    "Di sini nanti bisa tampil gambar interaktif",
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Tutup"),
                ),
              ],
            ),
          );
        },
      },
      {
        "icon": Icons.schedule,
        "label": "Jadwal Terapi",
        "onTap": () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SchedulesScreen()));
        },
      },
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3, // 3 kolom
      mainAxisSpacing: 0.5, // jarak vertikal lebih kecil
      crossAxisSpacing: 16, // jarak horizontal tetap
      childAspectRatio: 0.9, // agak memendek biar kotak lebih proporsional
      children: actionButtons.map((btn) {
        return _buildActionButton(
          icon: btn["icon"] as IconData,
          label: btn["label"] as String,
          onTap: btn["onTap"] as VoidCallback,
        );
      }).toList(),
    );
  }

  // Tombol aksi
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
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
  }
}
