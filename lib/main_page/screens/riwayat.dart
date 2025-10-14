import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class SignalHistory {
  final String activity; // judul aktivitas
  final String description; // detail aktivitas
  final DateTime createdAt;

  SignalHistory({
    required this.activity,
    required this.description,
    required this.createdAt,
  });
}

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final List<SignalHistory> _historyList = [];

  @override
  void initState() {
    super.initState();
    _loadDummyData();
  }

  // === Contoh Dummy Data ===
  void _loadDummyData() {
    _historyList.addAll([
      SignalHistory(
        activity: "Panggil Dokter",
        description: "Memanggil dokter karena demam tinggi.",
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      SignalHistory(
        activity: "Saya Haus",
        description: "Meminta minum karena merasa haus.",
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      SignalHistory(
        activity: "Saya Lapar",
        description: "Meminta makanan karena belum makan sejak pagi.",
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      SignalHistory(
        activity: "Tidur Siang",
        description: "Istirahat sejenak di kamar tidur.",
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);
    setState(() {});
  }

  // === Detail Drawer ===
  void _showSignalDrawer(SignalHistory signal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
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
                  signal.activity,
                  style: GoogleFonts.rubik(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  signal.description,
                  style: GoogleFonts.rubik(
                    fontSize: 16,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Waktu: ${DateFormat('d/M/yy HH:mm').format(signal.createdAt)}",
                  style: GoogleFonts.rubik(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  // === Widget Card Riwayat ===
  Widget _buildSignalCard(SignalHistory signal) {
    return GestureDetector(
      onTap: () => _showSignalDrawer(signal),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat("d/M/yy").format(signal.createdAt),
              style: GoogleFonts.rubik(fontSize: 12, color: Colors.grey[500]),
            ),
            const SizedBox(height: 6),
            Text(
              signal.activity,
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF00A795),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              signal.description,
              style: GoogleFonts.rubik(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // === Main UI ===
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Riwayat Sinyal",
          style: GoogleFonts.rubik(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: _historyList.isEmpty
            ? Center(
                child: Text(
                  "Belum ada riwayat sinyal",
                  style: GoogleFonts.rubik(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              )
            : ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _historyList.length,
                itemBuilder: (ctx, i) => _buildSignalCard(_historyList[i]),
              ),
      ),
    );
  }
}
