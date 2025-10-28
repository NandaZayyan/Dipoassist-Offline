import 'dart:convert';
import 'package:dipoassist/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final _storage = const FlutterSecureStorage();
  List<SignalHistory> _histories = [];
  bool _isLoading = true;
  String? _error;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndFetchHistory();
  }

  Future<void> _loadUserIdAndFetchHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // 🔹 Ambil user ID dari storage langsung
      final userId = await AuthService.getUserId();
      if (userId == null) {
        setState(() {
          _error = "User ID tidak ditemukan. Silakan login ulang.";
          _isLoading = false;
        });
        return;
      }

      setState(() => _userId = userId);

      // 🔹 Ambil token dari storage
      final token = await AuthService.getToken();
      if (token == null) {
        setState(() {
          _error = "Token tidak ditemukan. Silakan login ulang.";
          _isLoading = false;
        });
        return;
      }

      // 🔹 Fetch history
      await _fetchHistory(userId, token);
    } catch (e) {
      setState(() {
        _error = "Terjadi kesalahan: $e";
        _isLoading = false;
      });
    }
  }

  /// Ambil riwayat sinyal dari API
  Future<void> _fetchHistory(String userId, String token) async {
    try {
      final res = await http.get(
        Uri.parse("https://api.dipoassist.cloud/api/history/user/$userId"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List<dynamic> rawList = data["data"];
        setState(() {
          _histories = rawList.map((e) => SignalHistory.fromJson(e)).toList();
        });
      } else {
        final data = jsonDecode(res.body);
        setState(() {
          _error = data["meta"]?["message"] ?? "Gagal memuat data.";
        });
      }
    } catch (e) {
      setState(() {
        _error = "Terjadi kesalahan: $e";
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showDetail(SignalHistory history) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                Text(
                  history.predictedLabel.replaceAll("_", " ").toUpperCase(),
                  style: GoogleFonts.rubik(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Waktu: ${DateFormat('d/M/yy HH:mm').format(history.createdAt)}",
                  style: GoogleFonts.rubik(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Grafik EMG Signal:",
                  style: GoogleFonts.rubik(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: history.emgSignal
                              .asMap()
                              .entries
                              .map(
                                (e) => FlSpot(
                                  e.key.toDouble(),
                                  e.value.toDouble(),
                                ),
                              )
                              .toList(),
                          isCurved: true,
                          color: const Color(0xFF00A795),
                          dotData: FlDotData(show: false),
                          belowBarData: BarAreaData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(SignalHistory h) {
    return GestureDetector(
      onTap: () => _showDetail(h),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat("d/M/yy HH:mm").format(h.createdAt),
              style: GoogleFonts.rubik(fontSize: 12, color: Colors.grey[500]),
            ),
            const SizedBox(height: 4),
            Text(
              h.predictedLabel.replaceAll("_", " "),
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF00A795),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Tap untuk melihat detail grafik",
              style: GoogleFonts.rubik(fontSize: 13, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Riwayat Sinyal",
          style: GoogleFonts.rubik(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00A795)),
              )
            : _error != null
            ? Center(
                child: Text(
                  _error!,
                  style: GoogleFonts.rubik(color: Colors.red, fontSize: 16),
                ),
              )
            : _histories.isEmpty
            ? Center(
                child: Text(
                  "Belum ada riwayat sinyal",
                  style: GoogleFonts.rubik(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _histories.length,
                itemBuilder: (context, i) => _buildCard(_histories[i]),
              ),
      ),
    );
  }
}

/// 🧩 Model data riwayat sinyal
class SignalHistory {
  final int id;
  final String predictedLabel;
  final List<double> emgSignal;
  final DateTime createdAt;

  SignalHistory({
    required this.id,
    required this.predictedLabel,
    required this.emgSignal,
    required this.createdAt,
  });

  factory SignalHistory.fromJson(Map<String, dynamic> json) {
    dynamic rawSignal = json['emg_signal'];

    List<double> parsedSignal = [];

    // 🧠 Jika "emg_signal" berupa String JSON, parse dulu
    if (rawSignal is String) {
      try {
        final decoded = jsonDecode(rawSignal);
        if (decoded is List) {
          parsedSignal = decoded
              .map((e) => double.tryParse(e.toString()) ?? 0.0)
              .toList();
        }
      } catch (_) {
        parsedSignal = [];
      }
    } else if (rawSignal is List) {
      parsedSignal = rawSignal
          .map((e) => double.tryParse(e.toString()) ?? 0.0)
          .toList();
    }

    return SignalHistory(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      predictedLabel: json['predicted_label']?.toString() ?? '',
      emgSignal: parsedSignal,
      createdAt:
          DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "predicted_label": predictedLabel,
    "emg_signal": emgSignal,
    "created_at": createdAt.toIso8601String(),
  };
}
