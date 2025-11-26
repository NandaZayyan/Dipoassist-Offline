import 'dart:convert';
import 'package:dipoassist/main_page/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dipoassist/landing_page/widget/navigatonlandingpage.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _storage = const FlutterSecureStorage();

  bool _isLoading = false;

  bool _validateInputs() {
    if (_nameController.text.trim().isEmpty) {
      _showErrorNotif("Nama lengkap wajib diisi");
      return false;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showErrorNotif("Email wajib diisi");
      return false;
    }

    final emailRegex = RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+$");
    if (!emailRegex.hasMatch(email)) {
      _showErrorNotif("Format email tidak valid");
      return false;
    }

    if (_usernameController.text.trim().isEmpty) {
      _showErrorNotif("Username wajib diisi");
      return false;
    }

    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showErrorNotif("Nomor telepon wajib diisi");
      return false;
    }
    if (phone.length < 10) {
      _showErrorNotif("Nomor telepon minimal 10 digit");
      return false;
    }

    final pass = _passwordController.text.trim();
    if (pass.isEmpty) {
      _showErrorNotif("Password wajib diisi");
      return false;
    }
    if (pass.length < 3) {
      _showErrorNotif("Password minimal 3 karakter");
      return false;
    }

    return true;
  }

  // ==========================
  // REGISTER API CALL
  // ==========================
  Future<void> _register() async {
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("https://api.dipoassist.cloud/api/auth/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": _nameController.text.trim(),
          "email": _emailController.text.trim(),
          "username": _usernameController.text.trim(),
          "password": _passwordController.text.trim(),
          "phone_number": _phoneController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        final token = data["token"];
        final userId = data["id"].toString();

        await _storage.write(key: "auth_token", value: token);
        await _storage.write(key: "user_id", value: userId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                "Pendaftaran berhasil! Silakan login.",
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      } else {
        final message = data["meta"]?["message"] ?? "Pendaftaran gagal";
        if (mounted) _showErrorNotif(message);
      }
    } catch (e) {
      if (mounted) _showErrorNotif("Terjadi kesalahan: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ==========================
  // SNACKBAR ERROR
  // ==========================
  void _showErrorNotif(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ==========================
  // UI FORM
  // ==========================
  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF00A795);

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.black87,
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NavigationLandingPage(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                Text(
                  "Daftar\nSekarang",
                  style: GoogleFonts.rubik(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 48),

                _buildTextField(_nameController, "Nama Lengkap"),
                const SizedBox(height: 16),
                _buildTextField(
                  _emailController,
                  "Email",
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                _buildTextField(_usernameController, "Username"),
                const SizedBox(height: 16),
                _buildTextField(
                  _phoneController,
                  "Nomor Telepon",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  _passwordController,
                  "Password",
                  obscureText: true,
                ),
                const SizedBox(height: 24),

                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_validateInputs()) _register();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Daftar Sekarang",
                            style: GoogleFonts.rubik(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                const SizedBox(height: 32),

                const Center(
                  child: Text("OR", style: TextStyle(color: Colors.grey)),
                ),
                const SizedBox(height: 8),

                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: Text.rich(
                      TextSpan(
                        text: "Sudah punya akun? ",
                        style: GoogleFonts.rubik(color: Colors.grey[700]),
                        children: [
                          TextSpan(
                            text: "Masuk.",
                            style: GoogleFonts.rubik(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hintText, {
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      style: GoogleFonts.rubik(fontSize: 16),
    );
  }
}
