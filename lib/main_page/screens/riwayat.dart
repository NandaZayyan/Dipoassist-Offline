import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final Random _random = Random();

  List<SignalHistory> _allHistories = [];
  List<SignalHistory> _histories = [];

  bool _isLoading = true;
  String _selectedLabel = "";

  final List<String> labels = [
    "",
    "Panggil Dokter",
    "Tidur",
    "Dingin",
  ];

  @override
  void initState() {
    super.initState();
    _loadOfflineHistory();
  }

  Future<void> _loadOfflineHistory() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final now = DateTime.now();

    _allHistories = [
      SignalHistory(
        id: 1,
        predictedLabel: "Panggil Dokter",
        emgSignal: _generateDummySignal(seed: 1),
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      SignalHistory(
        id: 2,
        predictedLabel: "Panggil Dokter",
        emgSignal: _generateDummySignal(seed: 2),
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      SignalHistory(
        id: 3,
        predictedLabel: "Panggil Dokter",
        emgSignal: _generateDummySignal(seed: 3),
        createdAt: now.subtract(const Duration(minutes: 20)),
      ),
      SignalHistory(
        id: 4,
        predictedLabel: "Tidur",
        emgSignal: _generateDummySignal(seed: 4),
        createdAt: now.subtract(const Duration(minutes: 35)),
      ),
      SignalHistory(
        id: 5,
        predictedLabel: "Dingin",
        emgSignal: _generateDummySignal(seed: 5),
        createdAt: now.subtract(const Duration(minutes: 50)),
      ),
    ];

    if (!mounted) return;

    setState(() {
      _histories = List.from(_allHistories);
      _isLoading = false;
    });
  }

  List<double> _generateDummySignal({required int seed}) {
    final random = Random(seed);

    return List.generate(50, (index) {
      final baseWave = 45 + sin(index * 0.25) * 20;
      final noise = random.nextDouble() * 15;
      return baseWave + noise;
    });
  }

  void _applyFilter(String value) {
    setState(() {
      _selectedLabel = value;

      if (_selectedLabel.isEmpty) {
        _histories = List.from(_allHistories);
      } else {
        _histories = _allHistories
            .where((item) => item.predictedLabel == _selectedLabel)
            .toList();
      }
    });
  }

  Widget _buildLabelFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          isExpanded: true,
          value: _selectedLabel,
          style: GoogleFonts.rubik(
            fontSize: 14,
            color: Colors.black87,
          ),
          buttonStyleData: ButtonStyleData(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
              color: Colors.white,
            ),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 250,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white,
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 45,
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
          hint: Text(
            "Filter Label",
            style: GoogleFonts.rubik(color: Colors.grey[600]),
          ),
          items: labels
              .map(
                (label) => DropdownMenuItem(
                  value: label,
                  child: Text(label.isEmpty ? "Semua" : label),
                ),
              )
              .toList(),
          onChanged: (value) {
            _applyFilter(value ?? "");
          },
        ),
      ),
    );
  }

  Widget _buildCard(SignalHistory history) {
    return GestureDetector(
      onTap: () => _showDetail(history),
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
              DateFormat("d/M/yy HH:mm").format(history.createdAt),
              style: GoogleFonts.rubik(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              history.predictedLabel,
              style: GoogleFonts.rubik(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF00A795),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Tap untuk melihat detail grafik",
              style: GoogleFonts.rubik(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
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
                  history.predictedLabel.toUpperCase(),
                  style: GoogleFonts.rubik(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Waktu: ${DateFormat('d/M/yy HH:mm').format(history.createdAt)}",
                  style: GoogleFonts.rubik(
                    color: Colors.grey[700],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Grafik EMG Signal:",
                  style: GoogleFonts.rubik(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: 100,
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: history.emgSignal
                              .asMap()
                              .entries
                              .map(
                                (entry) => FlSpot(
                                  entry.key.toDouble(),
                                  entry.value.toDouble(),
                                ),
                              )
                              .toList(),
                          isCurved: true,
                          color: const Color(0xFF00A795),
                          barWidth: 3,
                          dotData: FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: const Color(0xFF00A795).withOpacity(0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaginationInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        "Menampilkan ${_histories.length} riwayat sinyal offline",
        style: GoogleFonts.rubik(
          fontSize: 13,
          color: Colors.grey[600],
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
                child: CircularProgressIndicator(
                  color: Color(0xFF00A795),
                ),
              )
            : Column(
                children: [
                  _buildLabelFilter(),
                  Expanded(
                    child: _histories.isEmpty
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
                            itemBuilder: (context, index) {
                              return _buildCard(_histories[index]);
                            },
                          ),
                  ),
                  _buildPaginationInfo(),
                ],
              ),
      ),
    );
  }
}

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
}