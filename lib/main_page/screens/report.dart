import 'dart:convert';
import 'package:dipoassist/main_page/screens/create_laporan.dart';
import 'package:dipoassist/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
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

      final userId = await AuthService.getUserId();
      final response = await http.get(
        Uri.parse("https://api.dipoassist.cloud/api/reports/user/$userId"),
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

  // ============================================================
  // 🔹 DETAIL BOTTOMSHEET (SAMA STYLE DENGAN HISTORY)
  // ============================================================
  void _showReportDetail(Map<String, dynamic> report) {
    final date = DateTime.tryParse(report["created_at"] ?? "");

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // drag indicator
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
                  report["title"] ?? "-",
                  style: GoogleFonts.rubik(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Tanggal: ${date != null ? DateFormat("d/M/yy HH:mm").format(date) : "-"}",
                  style: GoogleFonts.rubik(
                    color: Colors.grey[700],
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  "Isi Laporan:",
                  style: GoogleFonts.rubik(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  report["content"] ?? "-",
                  style: GoogleFonts.rubik(
                    fontSize: 15,
                    height: 1.5,
                    color: Colors.grey[800],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // 🔹 CARD LIST ITEM
  // ============================================================
  Widget _buildReportItem(Map<String, dynamic> report) {
    final date = DateTime.tryParse(report["created_at"] ?? "");
    final formattedDate = date != null
        ? DateFormat("d/M/yy").format(date)
        : "-";

    return GestureDetector(
      onTap: () => _showReportDetail(report), // <<== BOTTOMSHEET DI SINI
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedDate,
              style: GoogleFonts.rubik(fontSize: 12, color: Colors.grey[500]),
            ),
            const SizedBox(height: 6),
            Text(
              report["title"] ?? "-",
              style: GoogleFonts.rubik(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              report["content"] ?? "-",
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.rubik(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Tap untuk melihat detail",
              style: GoogleFonts.rubik(color: Colors.teal, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🔹 MAIN BUILD
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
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
                    "Laporan Perkembangan",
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
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        ElevatedButton(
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
                                builder: (_) => const TambahLaporanPage(),
                              ),
                            );
                            if (result == true) {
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

                        const SizedBox(height: 16),

                        ..._reports.map(_buildReportItem),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
