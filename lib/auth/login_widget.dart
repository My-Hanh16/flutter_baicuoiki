import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginWidget extends StatefulWidget {
  final VoidCallback? onLoginSuccess;

  const LoginWidget({super.key, this.onLoginSuccess});

  @override
  State<LoginWidget> createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  /// lỗi dưới ô mật khẩu
  String? _errorMessage;

  /// trạng thái đăng nhập thành công
  bool _loginSuccess = false;

  Future<void> _login() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
      _loginSuccess = false;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      /// ✅ LOGIN OK
      setState(() {
        _loginSuccess = true;
      });

      /// ⏳ delay giống app thật
      await Future.delayed(const Duration(milliseconds: 1200));

      if (!mounted) return;

      Navigator.of(context).pop();
      widget.onLoginSuccess?.call();
    } on FirebaseAuthException catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Tài khoản hoặc mật khẩu không đúng';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: 380,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF1F5), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "ĐĂNG NHẬP",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Chào mừng bạn quay lại 👋",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            /// EMAIL
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputStyle(
                icon: Icons.email_outlined,
                hint: "Email",
              ),
            ),

            const SizedBox(height: 16),

            /// PASSWORD
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: _inputStyle(
                icon: Icons.lock_outline,
                hint: "Mật khẩu",
              ).copyWith(
                errorText: _errorMessage,
              ),
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Chức năng đang phát triển"),
                    ),
                  );
                },
                child: const Text("Quên mật khẩu?"),
              ),
            ),

            const SizedBox(height: 12),

            /// LOGIN BUTTON
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _loading || _loginSuccess ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _loginSuccess ? Colors.green : Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: _loginSuccess
                    ? const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 28,
                      )
                    : _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "ĐĂNG NHẬP",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
              ),
            ),

            /// 🔥 THÊM: DÒNG BÁO ĐĂNG NHẬP THÀNH CÔNG
            if (_loginSuccess) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle, color: Colors.green, size: 18),
                  SizedBox(width: 6),
                  Text(
                    "Đăng nhập thành công",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 12),

            const Text(
              "Chưa có tài khoản?",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputStyle({
    required IconData icon,
    required String hint,
  }) {
    return InputDecoration(
      prefixIcon: Icon(icon),
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
