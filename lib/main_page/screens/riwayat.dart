import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class SignalHistory {
  final String activity; // judul aktivitas
  final String description; // detail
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
  List<SignalHistory> _historyList = [];

  @override
  void initState() {
    super.initState();
    _loadDummyData();
  }

  void _loadDummyData() {
    _historyList = [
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
    ];
    setState(() {});
  }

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
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    signal.activity,
                    style: GoogleFonts.rubik(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    signal.description,
                    style: GoogleFonts.rubik(
                      fontSize: 16,
                      color: Colors.black87,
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSignalCard(SignalHistory signal) {
    return GestureDetector(
      onTap: () => _showSignalDrawer(signal),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!, width: 1),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(16),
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
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              signal.description,
              style: GoogleFonts.rubik(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Riwayat Sinyal",
                style: GoogleFonts.rubik(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Catatan aktivitas atau permintaan yang pernah dikirim.",
                style: GoogleFonts.rubik(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Expanded(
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
                        itemCount: _historyList.length,
                        itemBuilder: (ctx, i) =>
                            _buildSignalCard(_historyList[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
