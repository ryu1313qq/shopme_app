import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // ตัวจัดการ Firebase Auth (มีแค่ตัวเดียวทั้งแอพ)
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // สมัครสมาชิกใหม่ด้วยอีเมล-รหัสผ่าน
  Future<User?> registerWithEmail(String email, String password) async {
    try {
      // ส่งข้อมูลไปสร้าง user บน Firebase แล้วรอผลลัพธ์
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user; // คืนค่า user ที่สร้างสำเร็จ
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e); // ถ้า error ให้แปลงเป็นข้อความอ่านง่าย
    }
  }

  // ล็อกอินด้วยอีเมล-รหัสผ่านที่มีอยู่แล้ว
  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  // ล็อกเอาท์ออกจากระบบ
  Future<void> logout() async {
    await _auth.signOut();
  }

  // เช็คด่วนว่าตอนนี้มี user ล็อกอินค้างอยู่ไหม (null = ไม่มีใครล็อกอิน)
  User? get currentUser => _auth.currentUser;

  // แปลง error code ของ Firebase ให้เป็นข้อความไทยที่ user เข้าใจ
  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'อีเมลนี้ถูกใช้สมัครแล้ว';
      case 'invalid-email':
        return 'รูปแบบอีเมลไม่ถูกต้อง';
      case 'weak-password':
        return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
      case 'user-not-found':
        return 'ไม่พบบัญชีนี้';
      case 'wrong-password':
        return 'รหัสผ่านไม่ถูกต้อง';
      case 'invalid-credential':
        return 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';
      default:
        return 'เกิดข้อผิดพลาด: ${e.message}';
    }
  }
}