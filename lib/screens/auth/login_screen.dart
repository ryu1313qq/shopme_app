import 'package:flutter/material.dart';
import 'package:shopme_app/screens/auth/register_screen.dart';
import 'package:shopme_app/screens/home/home_screen.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService(); //เรียกใช้ service ที่เขียนไว้
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _isFormFilled = false;

  @override
  void initState() {
    super.initState();
    // ผูก Listener ไว้กับทั้ง 2 ช่อง ให้คอยเช็คทุกครั้งที่พิมพ์
    _emailController.addListener(_checkFormFilled);
    _passwordController.addListener(_checkFormFilled);
  }

  // ฟังก์ชันเช็คว่ากรอกครบทั้ง 2 ช่องหรือยัง
  void _checkFormFilled() {
    final filled = _emailController.text.trim().isNotEmpty &&
        _passwordController.text.trim().isNotEmpty;
    // อัพเดตค่าเฉพาะตอนที่ค่าเปลี่ยนจริงๆ (กันการ rebuild ซ้ำซ้อนโดยไม่จำเป็น)
    if (filled != _isFormFilled) {
      setState(() => _isFormFilled = filled);
    }
  }

  @override
  void dispose() {
    _emailController.removeListener(_checkFormFilled); // เพิ่มบรรทัดนี้
    _passwordController.removeListener(_checkFormFilled); // เพิ่มบรรทัดนี้
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_emailController.text.trim().isEmpty ||
    _passwordController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'กรุณากรอกอีเมลและรหัสผ่าน' );
        return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.loginWithEmail(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    }
    catch (e) {
      setState(() => _errorMessage = e.toString());
    }
    finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 280,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF00C896), Color(0xFF6EEBB8)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                )
              ),

              child: SafeArea(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),

                    const SizedBox(height: 30),
                    Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.15),
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                )
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'เบอร์โทรศัพท์/อีเมล',
                      prefixIcon: const Icon(Icons.person_outline, color: Colors.grey),
                      // เส้นใต้ปกติ (ตอนยังไม่กด) สีเทาจางๆ
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey, width: 1),
                      ),
                      // เส้นใต้ตอน focus (กดเข้าไปกรอก) เปลี่ยนเป็นสีเขียวเข้ม
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF00C896), width: 2),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword, // ใช้ตัวแปรแทนการเขียน true ตรงๆ
                    decoration: InputDecoration(
                      hintText: 'รหัสผ่าน',
                      prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                      // ปุ่มไอคอนรูปตา ฝั่งขวาของช่อง
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          // สลับค่า true<->false ทุกครั้งที่กด แล้วสั่งวาดหน้าจอใหม่
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey, width: 1),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF00C896), width: 2),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {

                      },
                      child: const Text('ลืมรหัสผ่าน?'),
                    ),
                  ),
                  const SizedBox(height: 12),


                  ElevatedButton(
                    // กดปุ่มได้ก็ต่อเมื่อ กรอกครบ และ ไม่ได้กำลังโหลดอยู่
                    onPressed: (_isFormFilled && !_isLoading) ? _handleLogin : null,
                    style: ElevatedButton.styleFrom(
                      // สลับสีตามสถานะกรอกข้อมูลครบไหม
                      backgroundColor: _isFormFilled ? const Color(0xFF00C896) : Colors.grey[300],
                      foregroundColor: _isFormFilled ? Colors.white : Colors.grey[600],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),

                     child: _isLoading
                      ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                      : const Text('เข้าสู่ระบบ'),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('ยังไม่มีบัญชีใช่ไหม?'),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const RegisterScreen()),
                            );
                          },
                           child: const Text('สมัครสมาชิกเลย'),
                        ),
                      ],
                    )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}