import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:dipoassist/main_page/screens/login.dart';
import 'package:dipoassist/main_page/screens/pengaturan/akun.dart';
import 'package:dipoassist/main_page/screens/pengaturan/keamanan.dart';
import 'package:dipoassist/main_page/screens/pengaturan/notifikasi.dart';
import 'package:dipoassist/main_page/screens/pengaturan/bantuan.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _profileImageAsset =
      "assets/images/gambar interaktif/nanda.jpeg";

  bool _isLoading = true;

  String _name = "Nanda";
  String _email = "nandazn123@gmail.com";

  @override
  void initState() {
    super.initState();
    _loadOfflineUser();
  }

  Future<void> _loadOfflineUser() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final savedName = await _storage.read(key: "offline_name");
    final savedEmail = await _storage.read(key: "offline_email");

    final loginName = await _storage.read(key: "user_name");
    final loginEmail = await _storage.read(key: "user_email");

    if (!mounted) return;

    setState(() {
      _name = savedName ?? loginName ?? "Nanda";
      _email = savedEmail ?? loginEmail ?? "nandazn123@gmail.com";
      _isLoading = false;
    });
  }

  Future<void> _logout(BuildContext context) async {
    await _storage.delete(key: "auth_token");
    await _storage.delete(key: "user_id");
    await _storage.delete(key: "user_email");
    await _storage.delete(key: "user_name");
    await _storage.delete(key: "user_role");

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  String _getInitials(String fullName) {
    final parts = fullName.trim().split(" ");

    if (parts.isEmpty || fullName.trim().isEmpty) {
      return "U";
    }

    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts[0][0] + parts.last[0]).toUpperCase();
  }

  Widget _buildLoadingPage() {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Pengaturan Akun",
          style: GoogleFonts.rubik(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF00A795),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.rubikTextTheme(
      Theme.of(context).textTheme,
    );

    if (_isLoading) {
      return _buildLoadingPage();
    }

    final initials = _getInitials(_name);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Pengaturan Akun",
          style: GoogleFonts.rubik(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: DefaultTextStyle(
        style: textTheme.bodyMedium!,
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          children: [
Row(
  children: [
    CircleAvatar(
      radius: 36,
      backgroundColor: Colors.teal.shade100,
      backgroundImage: const AssetImage(_profileImageAsset),
    ),

    const SizedBox(width: 16),

    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _name,
            style: textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _email,
            style: GoogleFonts.rubik(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    ),
  ],
),

            const SizedBox(height: 20),

            const Divider(
              height: 1,
              color: Color(0xFFEAEAEA),
            ),

            const SizedBox(height: 16),

            _buildSettingItem(
              icon: Icons.person_outline,
              title: "Akun",
              subtitle: "Edit profil dan data akun",
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AkunPage()),
                );

                _loadOfflineUser();
              },
            ),

            _buildSettingItem(
              icon: Icons.lock_outline,
              title: "Keamanan",
              subtitle: "Kelola password akun offline",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KeamananPage()),
              ),
            ),

            _buildSettingItem(
              icon: Icons.notifications_none_rounded,
              title: "Notifikasi",
              subtitle: "Atur nada dering dan notifikasi",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotifikasiPage()),
              ),
            ),

            _buildSettingItem(
              icon: Icons.help_outline_rounded,
              title: "Bantuan",
              subtitle: "Pusat bantuan dan panduan aplikasi",
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BantuanPage()),
              ),
            ),

            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFFEAEAEA),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF00A795),
              size: 26,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.rubik(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    subtitle,
                    style: GoogleFonts.rubik(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}