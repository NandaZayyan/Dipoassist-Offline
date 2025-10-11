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
      title: 'dipoassist',
      debugShowCheckedModeBanner:
          false, // <-- ini untuk hilangkan tulisan DEBUG
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00A795)),
        useMaterial3: true,
        textTheme: GoogleFonts.rubikTextTheme(Theme.of(context).textTheme),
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
