import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class KeamananPage extends StatelessWidget {
  const KeamananPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Keamanan",
          style: GoogleFonts.rubik(fontWeight: FontWeight.bold),
        ),
      ),
      body: const Center(
        child: Text(
          "Kelola password & keamanan akun",
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
