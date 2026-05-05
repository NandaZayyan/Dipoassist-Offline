import 'package:dipoassist/main_page/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dipoassist/landing_page/widget/navigatonlandingpage.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _isLoading = false;
  bool _obscurePassword = true;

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

    final password = _passwordController.text.trim();

    if (password.isEmpty) {
      _showErrorNotif("Password wajib diisi");
      return false;
    }

    if (password.length < 3) {
      _showErrorNotif("Password minimal 3 karakter");
      return false;
    }

    return true;
  }

  Future<void> _register() async {
    if (!_validateInputs()) return;

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();

    await _storage.write(key: "auth_token", value: "dummy_token_register");
    await _storage.write(key: "user_id", value: "1");
    await _storage.write(key: "user_name", value: name);
    await _storage.write(key: "user_email", value: email);
    await _storage.write(key: "user_username", value: username);
    await _storage.write(key: "user_phone", value: phone);
    await _storage.write(key: "user_role", value: "user");
    await _storage.write(key: "offline_password", value: password);

    await _storage.write(key: "offline_name", value: name);
    await _storage.write(key: "offline_email", value: email);
    await _storage.write(key: "offline_username", value: username);
    await _storage.write(key: "offline_phone", value: phone);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Pendaftaran berhasil! Silakan login.",
          style: GoogleFonts.rubik(color: Colors.white),
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _showErrorNotif(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.rubik(color: Colors.white),
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hintText, {
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: Colors.grey[100],
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      style: GoogleFonts.rubik(fontSize: 16),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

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
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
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

                _buildTextField(
                  _nameController,
                  "Nama Lengkap",
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  _emailController,
                  "Email",
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 16),

                _buildTextField(
                  _usernameController,
                  "Username",
                ),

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
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 24),

                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: primaryColor,
                        ),
                      )
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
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
                  child: Text(
                    "OR",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 8),

                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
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
}