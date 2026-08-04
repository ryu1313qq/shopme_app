import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  int _currentStep = 0; // 0 = อีเมล, 1 = รหัสผ่าน, 2 = ยืนยันรหัสผ่าน
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true; // ช่องยืนยันรหัสผ่าน มีปุ่มเปิด-ปิดของตัวเอง
  bool _isCurrentFieldFilled = false;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // ผูก listener กับทั้ง 3 ช่อง ให้เช็คทุกครั้งที่พิมพ์
    _emailController.addListener(_checkFieldFilled);
    _passwordController.addListener(_checkFieldFilled);
    _confirmPasswordController.addListener(_checkFieldFilled);
  }

  // เช็คว่าช่องของ step ปัจจุบัน มีข้อมูลหรือยัง
  void _checkFieldFilled() {
    bool filled;
    if (_currentStep == 0) {
      filled = _emailController.text.trim().isNotEmpty;
    } else if (_currentStep == 1) {
      filled = _passwordController.text.isNotEmpty;
    } else {
      filled = _confirmPasswordController.text.isNotEmpty;
    }

    if (filled != _isCurrentFieldFilled) {
      setState(() => _isCurrentFieldFilled = filled);
    }
  }

  @override
  void dispose() {
    _emailController.removeListener(_checkFieldFilled);
    _passwordController.removeListener(_checkFieldFilled);
    _confirmPasswordController.removeListener(_checkFieldFilled);
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ฟังก์ชันกดปุ่ม "ต่อไป" - เช็คแต่ละ step ก่อนค่อยขยับ
  void _handleNext() {
    setState(() => _errorMessage = null); // เคลียร์ error เก่าทุกครั้งที่กด

    if (_currentStep == 0) {
      // Step 0: เช็คว่ากรอกอีเมลหรือยัง
      if (_emailController.text.trim().isEmpty) {
        setState(() => _errorMessage = 'กรุณากรอกอีเมล');
        return;
      }
      // เช็ครูปแบบอีเมลคร่าวๆ (ต้องมี @ อยู่ในนั้น)
      if (!_emailController.text.contains('@')) {
        setState(() => _errorMessage = 'รูปแบบอีเมลไม่ถูกต้อง');
        return;
      }
      setState(() => _currentStep = 1);
      _checkFieldFilled(); // ผ่าน ไป step ถัดไป
    } else if (_currentStep == 1) {
      // Step 1: เช็ครหัสผ่าน
      if (_passwordController.text.isEmpty) {
        setState(() => _errorMessage = 'กรุณากรอกรหัสผ่าน');
        return;
      }
      if (_passwordController.text.length < 6) {
        setState(() => _errorMessage = 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร');
        return;
      }
      setState(() => _currentStep = 2); // ผ่าน ไป step สุดท้าย
      _checkFieldFilled();
    }
  }

  // ฟังก์ชันกดปุ่ม back - ย้อน step หรือออกจากหน้าถ้าอยู่ step แรก
  void _handleBack() {
    if (_currentStep == 0) {
      Navigator.pop(context); // step แรก กด back = ออกจากหน้า Register
    } else {
      setState(() {
        _currentStep--; // ย้อนกลับ step ก่อนหน้า
        _errorMessage = null;
      });
      _checkFieldFilled();
    }
  }

  // ฟังก์ชันกดปุ่ม "สมัครสมาชิก" ใน step สุดท้าย (step 2)
  Future<void> _handleRegister() async {
    // เช็คว่ากรอกช่องยืนยันรหัสผ่านหรือยัง
    if (_confirmPasswordController.text.isEmpty) {
      setState(() => _errorMessage = 'กรุณายืนยันรหัสผ่าน');
      return;
    }

    // เช็คว่ารหัสผ่านตรงกับที่กรอกไว้ใน step 1 ไหม
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _errorMessage = 'รหัสผ่านไม่ตรงกัน');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.registerWithEmail(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      // สมัครสำเร็จ - กลับไปหน้า Login ให้ user login ด้วยบัญชีที่เพิ่งสร้าง
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header เขียว gradient เหมือนหน้า Login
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
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // แถวเดียวกัน: ปุ่ม back ซ้ายสุด + ข้อความหัวข้อกึ่งกลาง
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: _handleBack,
                          ),
                        ),
                        const Text(
                          'สมัครสมาชิก',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    // โลโก้ตรงกลาง เหมือนหน้า Login
                    Container(
                      width: 140,
                      height: 140,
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
                ),
              ),
            ),
            // เนื้อหาฟอร์ม เปลี่ยนไปตาม step
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // แสดง error message ถ้ามี
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // แสดงช่องกรอกตาม step ปัจจุบันเท่านั้น
                  if (_currentStep == 0) _buildEmailField(),
                  if (_currentStep == 1) _buildPasswordField(),
                  if (_currentStep == 2) _buildConfirmPasswordField(),

                  const SizedBox(height: 32),

                  // ปุ่มด้านล่าง - เปลี่ยนข้อความ/การทำงานตาม step
                  ElevatedButton(
                    onPressed: (_isCurrentFieldFilled && !_isLoading)
                        ? (_currentStep == 2 ? _handleRegister : _handleNext)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isCurrentFieldFilled ? const Color(0xFF00C896) : Colors.grey[300],
                      foregroundColor:
                          _isCurrentFieldFilled ? Colors.white : Colors.grey[600],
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
                        : Text(_currentStep == 2 ? 'สมัครสมาชิก' : 'ต่อไป'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // แยกฟังก์ชันสร้างช่องกรอกแต่ละ step ออกมา (อ่านง่ายกว่าเขียนซ้อนกันหมด)
  Widget _buildEmailField() {
    return TextField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      autofocus: true, // เปิดคีย์บอร์ดรอทันทีที่เข้า step นี้
      decoration: InputDecoration(
        hintText: 'อีเมล',
        prefixIcon: const Icon(Icons.email_outlined, color: Colors.grey),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey, width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF00C896), width: 2),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'รหัสผ่าน',
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.grey,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey, width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF00C896), width: 2),
        ),
      ),
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'ยืนยันรหัสผ่าน',
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: Colors.grey,
          ),
          onPressed: () =>
              setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey, width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF00C896), width: 2),
        ),
      ),
    );
  }
}