import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dipoassist/landing_page/loading.dart';
import 'package:dipoassist/services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// ===== Background handler harus top-level =====
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Tampilkan notifikasi menggunakan local notification
  await NotificationService.showNotification(message);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Inisialisasi NotificationService (foreground)
  await NotificationService.initialize();

  runApp(const DipoAssist());
}

class DipoAssist extends StatelessWidget {
  const DipoAssist({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DipoAssist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00A795)),
        useMaterial3: true,

        // Gunakan Rubik di seluruh text
        textTheme: GoogleFonts.rubikTextTheme(),
        fontFamily: GoogleFonts.rubik().fontFamily,

        // Transisi halus seperti iOS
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
