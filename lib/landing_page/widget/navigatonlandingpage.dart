import 'package:dipoassist/main_page/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:dipoassist/landing_page/landingpage1.dart';
import 'package:dipoassist/landing_page/landingpage2.dart';
import 'package:dipoassist/landing_page/landingpage3.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class NavigationLandingPage extends StatefulWidget {
  const NavigationLandingPage({super.key});

  @override
  State<NavigationLandingPage> createState() => _NavigationLandingPageState();
}

class _NavigationLandingPageState extends State<NavigationLandingPage> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    LandingPage1(),
    LandingPage2(),
    LandingPage3(),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: _pages,
          ),

          // DOTS INDICATOR
          Positioned(
            bottom: 100,
            child: SmoothPageIndicator(
              controller: _controller,
              count: _pages.length,
              effect: const ExpandingDotsEffect(
                activeDotColor: Color(0xFF00A795),
                dotColor: Colors.grey,
                dotHeight: 8,
                dotWidth: 8,
                spacing: 6,
              ),
            ),
          ),

          // NEXT BUTTON
          Positioned(
            bottom: 30,
            child: ElevatedButton(
              onPressed: () {
                if (_currentIndex < _pages.length - 1) {
                  _controller.nextPage(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                  );
                } else {
                  // kalau sudah di halaman terakhir, route ke LoginScreen
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                backgroundColor: const Color(0xFF00A795),
                padding: const EdgeInsets.all(16),
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
