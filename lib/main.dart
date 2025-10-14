import 'package:dipoassist/landing_page/loading.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const DipoAssist());
}

class DipoAssist extends StatelessWidget {
  const DipoAssist({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DipoAssist',
      debugShowCheckedModeBanner:
          false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00A795)),
          useMaterial3: true,

          // Terapkan Rubik ke seluruh text di aplikasi
          textTheme: GoogleFonts.rubikTextTheme(),

          // Pastikan semua komponen Flutter (AppBar, TextField, Button) ikut pakai Rubik
          fontFamily: GoogleFonts.rubik().fontFamily,

          // Transisi halaman halus seperti iOS di semua platform
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),
      home: const Loading(),
    );
  }
}
