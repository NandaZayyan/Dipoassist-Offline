import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';

class AkunPage extends StatefulWidget {
  const AkunPage({super.key});

  @override
  State<AkunPage> createState() => _AkunPageState();
}

class _AkunPageState extends State<AkunPage> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _assetImagePath =
      "assets/images/gambar interaktif/nanda.jpeg";

  bool _isLoading = true;
  bool _isSaving = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOfflineAccount();
  }

  Future<void> _loadOfflineAccount() async {
    await Future.delayed(const Duration(milliseconds: 400));

    final savedName = await _storage.read(key: "offline_name");
    final savedEmail = await _storage.read(key: "offline_email");
    final savedUsername = await _storage.read(key: "offline_username");
    final savedPhone = await _storage.read(key: "offline_phone");

    if (!mounted) return;

    setState(() {
      _nameController.text = savedName ?? "Nanda";
      _emailController.text = savedEmail ?? "nandazn123@gmail.com";
      _usernameController.text = savedUsername ?? "nandazn";
      _phoneController.text = savedPhone ?? "085950518196";
      _isLoading = false;
    });
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);

    await Future.delayed(const Duration(milliseconds: 500));

    await _storage.write(key: "offline_name", value: _nameController.text);
    await _storage.write(key: "offline_email", value: _emailController.text);
    await _storage.write(
      key: "offline_username",
      value: _usernameController.text,
    );
    await _storage.write(key: "offline_phone", value: _phoneController.text);

    if (!mounted) return;

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Data akun berhasil disimpan",
          style: GoogleFonts.rubik(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF00A795),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF00A795), width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey, width: 0.3),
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
                    "Akun Saya",
                    style: GoogleFonts.rubik(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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
                  : Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListView(
                        children: [
                          Center(
                            child: CircleAvatar(
                              radius: 52,
                              backgroundColor: Colors.teal.shade100,
                              backgroundImage: const AssetImage(
                                _assetImagePath,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          const SizedBox(height: 24),

                          TextField(
                            controller: _nameController,
                            decoration: _inputDecoration("Nama"),
                          ),

                          const SizedBox(height: 16),

                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: _inputDecoration("Email"),
                          ),

                          const SizedBox(height: 16),

                          TextField(
                            controller: _usernameController,
                            decoration: _inputDecoration("Username"),
                          ),

                          const SizedBox(height: 16),

                          TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDecoration("Telepon"),
                          ),

                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00A795),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _isSaving ? null : _saveChanges,
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "Simpan Perubahan",
                                      style: GoogleFonts.rubik(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}