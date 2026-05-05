import 'dart:convert';

import 'package:dipoassist/main_page/screens/create_laporan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;

  static const String _offlineReportsKey = "offline_reports";

  @override
  void initState() {
    super.initState();
    _loadOfflineReports();
  }

  Future<void> _loadOfflineReports() async {
    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 400));

    final rawData = await _storage.read(key: _offlineReportsKey);

    List<Map<String, dynamic>> loadedReports = [];

    if (rawData != null && rawData.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawData);

        if (decoded is List) {
          loadedReports = decoded.map((item) {
            final report = Map<String, dynamic>.from(item as Map);

            report.remove("status");

            return report;
          }).toList();

          await _storage.write(
            key: _offlineReportsKey,
            value: jsonEncode(loadedReports),
          );
        }
      } catch (_) {
        loadedReports = [];
      }
    }

    if (!mounted) return;

    setState(() {
      _reports = loadedReports;
      _isLoading = false;
    });
  }

  void _showReportDetail(Map<String, dynamic> report) {
    final date = DateTime.tryParse(report["created_at"]?.toString() ?? "");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  Text(
                    report["title"]?.toString() ?? "-",
                    style: GoogleFonts.rubik(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Tanggal: ${date != null ? DateFormat("d/M/yy HH:mm").format(date) : "-"}",
                    style: GoogleFonts.rubik(
                      color: Colors.grey.shade700,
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
                    report["content"]?.toString() ?? "-",
                    style: GoogleFonts.rubik(
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.grey.shade800,
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReportItem(Map<String, dynamic> report) {
    final date = DateTime.tryParse(report["created_at"]?.toString() ?? "");

    final formattedDate = date != null
        ? DateFormat("d/M/yy").format(date)
        : "-";

    return GestureDetector(
      onTap: () => _showReportDetail(report),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: Colors.grey.shade300,
          ),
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
              style: GoogleFonts.rubik(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              report["title"]?.toString() ?? "-",
              style: GoogleFonts.rubik(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              report["content"]?.toString() ?? "-",
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.rubik(
                fontSize: 14,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Tap untuk melihat detail",
              style: GoogleFonts.rubik(
                color: Colors.teal,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        "Belum ada laporan perkembangan",
        style: GoogleFonts.rubik(
          color: Colors.grey.shade600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00A795),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          vertical: 14,
        ),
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
          await _loadOfflineReports();
        }
      },
      child: Text(
        "+ Buat Laporan Baru",
        style: GoogleFonts.rubik(
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 20,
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
                    "Laporan Perkembangan",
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

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF00A795),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _buildCreateButton(),

                        const SizedBox(height: 16),

                        if (_reports.isEmpty)
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.45,
                            child: _buildEmptyState(),
                          )
                        else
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