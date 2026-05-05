import 'package:dipoassist/main_page/screens/login.dart';
import 'package:dipoassist/main_page/screens/verify-otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';

class ChangePasswordScreen extends StatefulWidget {
  final String email;
  final String otp;

  const ChangePasswordScreen({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;
  bool _isObscure = true;

  static const String _defaultEmail = "nandazn123@gmail.com";
  static const String _validOtp = "123456";

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    final email = widget.email.trim();
    final otp = widget.otp.trim();
    final newPassword = _newPasswordController.text.trim();

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 500));

    final savedEmail = await _storage.read(key: "user_email");
    final validEmail = savedEmail ?? _defaultEmail;

    if (email != validEmail) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showErrorNotif("Email tidak terdaftar");
      return;
    }

    if (otp != _validOtp) {
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showErrorNotif("OTP tidak valid");
      return;
    }

    await _storage.write(
      key: "offline_password",
      value: newPassword,
    );

    await _storage.write(
      key: "user_email",
      value: email,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Password berhasil diubah",
          style: GoogleFonts.rubik(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF00A795),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    _newPasswordController.clear();
    _confirmPasswordController.clear();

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

  InputDecoration _inputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: Colors.grey[100],
      suffixIcon: IconButton(
        icon: Icon(
          _isObscure ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey,
        ),
        onPressed: () {
          setState(() {
            _isObscure = !_isObscure;
          });
        },
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.2,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF00A795);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            child: Form(
              key: _formKey,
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
                          builder: (_) => VerifyOtpScreen(
                            email: widget.email,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Ubah Password",
                    style: GoogleFonts.rubik(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    "Masukkan password baru untuk akun ${widget.email}.",
                    style: GoogleFonts.rubik(
                      color: Colors.grey[700],
                    ),
                  ),

                  const SizedBox(height: 48),

                  TextFormField(
                    controller: _newPasswordController,
                    obscureText: _isObscure,
                    decoration: _inputDecoration("Password Baru"),
                    style: GoogleFonts.rubik(fontSize: 16),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Password baru harus diisi";
                      }

                      if (value.trim().length < 8) {
                        return "Password minimal 8 karakter";
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _isObscure,
                    decoration: _inputDecoration("Konfirmasi Password Baru"),
                    style: GoogleFonts.rubik(fontSize: 16),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Konfirmasi password harus diisi";
                      }

                      if (value.trim() !=
                          _newPasswordController.text.trim()) {
                        return "Konfirmasi password tidak cocok";
                      }

                      return null;
                    },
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
                            onPressed: _changePassword,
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
                              "Ubah Password",
                              style: GoogleFonts.rubik(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}