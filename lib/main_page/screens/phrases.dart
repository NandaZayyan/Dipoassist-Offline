import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';

class PhrasesScreen extends StatefulWidget {
  const PhrasesScreen({super.key});

  @override
  State<PhrasesScreen> createState() => _PhrasesScreenState();
}

class _PhrasesScreenState extends State<PhrasesScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  List<Map<String, dynamic>> _phrases = [];
  bool _isLoading = true;

  static const String _offlineUrgencyKey = "offline_phrase_urgency";

  @override
  void initState() {
    super.initState();
    _loadOfflinePhrases();
  }

  Future<void> _loadOfflinePhrases() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final rawUrgency = await _storage.read(key: _offlineUrgencyKey);
    Map<String, dynamic> savedUrgency = {};

    if (rawUrgency != null && rawUrgency.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUrgency);
        if (decoded is Map) {
          savedUrgency = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        savedUrgency = {};
      }
    }

    final offlinePhrases = [
      {
        "id": "1",
        "text": "Saya Haus",
        "is_urgent": savedUrgency["1"],
      },
      {
        "id": "2",
        "text": "Panggil Dokter",
        "is_urgent": savedUrgency["2"],
      },
      {
        "id": "3",
        "text": "Sakit Kepala",
        "is_urgent": savedUrgency["3"],
      },
      {
        "id": "4",
        "text": "Tidur",
        "is_urgent": savedUrgency["4"],
      },
      {
        "id": "5",
        "text": "Toilet",
        "is_urgent": savedUrgency["5"],
      },
      {
        "id": "6",
        "text": "Dingin",
        "is_urgent": savedUrgency["6"],
      },
      {
        "id": "7",
        "text": "Panas",
        "is_urgent": savedUrgency["7"],
      },
      {
        "id": "8",
        "text": "Mual",
        "is_urgent": savedUrgency["8"],
      },
    ];

    if (!mounted) return;

    setState(() {
      _phrases = offlinePhrases;
      _isLoading = false;
    });
  }

  Future<void> _saveUrgency(String phraseId, bool isUrgent) async {
    final updatedPhrases = _phrases.map((phrase) {
      if (phrase["id"] == phraseId) {
        return {
          ...phrase,
          "is_urgent": isUrgent,
        };
      }

      return phrase;
    }).toList();

    final Map<String, dynamic> urgencyMap = {};

    for (final phrase in updatedPhrases) {
      urgencyMap[phrase["id"].toString()] = phrase["is_urgent"];
    }

    await _storage.write(
      key: _offlineUrgencyKey,
      value: jsonEncode(urgencyMap),
    );

    if (!mounted) return;

    setState(() {
      _phrases = updatedPhrases;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF00A795),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Text(
          "Status frasa berhasil disimpan secara offline",
          style: GoogleFonts.rubik(color: Colors.white),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showUrgencyBottomSheet(Map<String, dynamic> phrase) {
    bool? selectedValue = phrase["is_urgent"];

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
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      "Tandai Frasa",
                      style: GoogleFonts.rubik(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      phrase["text"] ?? "-",
                      style: GoogleFonts.rubik(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Text(
                              "Mendesak",
                              style: GoogleFonts.rubik(
                                color: selectedValue == true
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            selected: selectedValue == true,
                            selectedColor: Colors.red,
                            backgroundColor: Colors.grey.shade200,
                            onSelected: (_) {
                              setModalState(() {
                                selectedValue = true;
                              });
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: ChoiceChip(
                            label: Text(
                              "Tidak Mendesak",
                              style: GoogleFonts.rubik(
                                color: selectedValue == false
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            selected: selectedValue == false,
                            selectedColor: Colors.green,
                            backgroundColor: Colors.grey.shade200,
                            onSelected: (_) {
                              setModalState(() {
                                selectedValue = false;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: selectedValue == null
                              ? Colors.grey
                              : const Color(0xFF00A795),
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: selectedValue == null
                            ? null
                            : () async {
                                Navigator.pop(context);

                                await _saveUrgency(
                                  phrase["id"].toString(),
                                  selectedValue!,
                                );
                              },
                        child: Text(
                          "Simpan",
                          style: GoogleFonts.rubik(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPhraseCard(Map<String, dynamic> phrase) {
    final String text = phrase["text"] ?? "Tanpa Teks";
    final bool? isUrgent = phrase["is_urgent"];

    String statusText;
    Color statusColor;
    IconData statusIcon;

    if (isUrgent == true) {
      statusText = "Mendesak";
      statusColor = Colors.red;
      statusIcon = Icons.warning_amber_rounded;
    } else if (isUrgent == false) {
      statusText = "Tidak Mendesak";
      statusColor = Colors.green;
      statusIcon = Icons.check_circle_outline;
    } else {
      statusText = "Belum Ditandai";
      statusColor = Colors.grey;
      statusIcon = Icons.help_outline;
    }

    return GestureDetector(
      onTap: () => _showUrgencyBottomSheet(phrase),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                color: Color(0xFF00A795),
                size: 20,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: GoogleFonts.rubik(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Row(
                    children: [
                      Icon(
                        statusIcon,
                        size: 16,
                        color: statusColor,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        statusText,
                        style: GoogleFonts.rubik(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        "Belum ada frasa",
        style: GoogleFonts.rubik(
          color: Colors.grey.shade600,
          fontSize: 14,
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
                    "Pilih Frasa",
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
                  : _phrases.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _phrases.length,
                          itemBuilder: (context, index) {
                            return _buildPhraseCard(_phrases[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}