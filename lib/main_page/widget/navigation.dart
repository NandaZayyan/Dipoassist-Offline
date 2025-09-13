import 'package:dipoassist/main_page/screens/pengaturan.dart';
import 'package:flutter/material.dart';
import 'package:dipoassist/main_page/screens/laporkan.dart';
import 'package:dipoassist/main_page/screens/beranda.dart';
import 'package:dipoassist/main_page/screens/riwayat.dart';

class NavigationPage extends StatefulWidget {
  static final GlobalKey<_NavigationPageState> navKey =
      GlobalKey<_NavigationPageState>();

  final int initialIndex;

  const NavigationPage({super.key, this.initialIndex = 0});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const Beranda(),
    const RiwayatPage(),
    const Laporkan(),
    const PengaturanPage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9), // semi transparan
          border: const Border(
            top: BorderSide(
              color: Colors.black12, // border tipis di atas
              width: 0.8,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: changeTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent, // biar ikut Container
          elevation: 0,
          selectedItemColor: const Color(0xFF00A795), // warna utama (active)
          unselectedItemColor: Colors.black54,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          iconSize: 22, // icon lebih kecil
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.report),
              label: 'Laporkan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}
