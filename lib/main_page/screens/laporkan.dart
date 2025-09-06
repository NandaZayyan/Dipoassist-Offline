import 'dart:convert';
import 'package:dipoassist/main_page/screens/create-laporan.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class Laporkan extends StatefulWidget {
  const Laporkan({super.key});

  @override
  State<Laporkan> createState() => _LaporkanState();
}

class _LaporkanState extends State<Laporkan> {
  final _storage = const FlutterSecureStorage();
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    try {
      final token = await _storage.read(key: "auth_token");
      if (token == null) {
        setState(() {
          _errorMessage = "Token tidak ditemukan. Silakan login ulang.";
          _isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse("http://localhost:5000/api/reports/user"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        setState(() {
          _reports = List<Map<String, dynamic>>.from(body["data"]);
          _isLoading = false;
        });
      } else {
        final body = json.decode(response.body);
        setState(() {
          _errorMessage = body["meta"]?["message"] ?? "Gagal memuat laporan";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Terjadi kesalahan: $e";
        _isLoading = false;
      });
    }
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    final date = DateTime.tryParse(report["created_at"] ?? "");
    final formattedDate =
        date != null ? DateFormat("d/M/yy").format(date) : "-";

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(
            color: Colors.grey[300]!, width: 1), // border tipis muted
        borderRadius: BorderRadius.circular(12),
        color: Colors.white, // card putih
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formattedDate,
            style: GoogleFonts.rubik(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            report["title"] ?? "-",
            style: GoogleFonts.rubik(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            report["content"] ?? "-",
            style: GoogleFonts.rubik(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // background putih
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header modern
              Text(
                "Laporkan Masalah",
                style: GoogleFonts.rubik(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Laporkan kendala atau masalah yang kamu alami agar admin segera menindaklanjuti.",
                style: GoogleFonts.rubik(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),

              // Tombol tambah laporan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal[200],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const TambahLaporanPage()),
                    );
                    if (result == true) {
                      // Jika laporan berhasil ditambahkan, refresh list
                      _fetchReports();
                    }
                  },
                  child: Text(
                    "+ Buat Laporan Baru",
                    style: GoogleFonts.rubik(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // List laporan
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                        ? Center(
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.rubik(color: Colors.red),
                            ),
                          )
                        : _reports.isEmpty
                            ? Center(
                                child: Text(
                                  "Belum ada laporan",
                                  style: GoogleFonts.rubik(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: _reports.length,
                                itemBuilder: (ctx, i) =>
                                    _buildReportCard(_reports[i]),
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
