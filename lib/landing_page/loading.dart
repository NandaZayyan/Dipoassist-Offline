import 'package:flutter/material.dart';
import 'package:dipoassist/main_page/widget/navigation.dart';
import 'package:dipoassist/landing_page/widget/navigatonlandingpage.dart';
import 'package:dipoassist/services/auth_service.dart';


class Loading extends StatefulWidget {
  const Loading({super.key});

  @override
  State<Loading> createState() => _LoadingState();
}

class _LoadingState extends State<Loading> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    // tampilkan splash minimal 2-3 detik biar logo sempat kelihatan
    await Future.delayed(const Duration(seconds: 3));

    final token = await AuthService.getToken();
    final user = await AuthService.getUser();

    if (!mounted) return;

    if (token != null && user != null) {
      // User sudah login → langsung ke halaman utama
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NavigationPage()),
      );
    } else {
      // User belum login → lanjut ke landing pages
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NavigationLandingPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 40),

              Column(
                children: [
                  Image.asset("assets/images/logo/logo.jpg", height: 120),
                  const SizedBox(height: 20),
                  const Text(
                    "DipoAssist",
                    style: TextStyle(
                      fontFamily: 'Figtree',
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "DIPONEGORO AI-POWERED\nCOMMUNICATION ASSIST",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Figtree',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  children: const [
                    Text(
                      "Powered By",
                      style: TextStyle(
                        fontFamily: 'Figtree',
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "Computer Engineering\nDiponegoro University",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Figtree',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
