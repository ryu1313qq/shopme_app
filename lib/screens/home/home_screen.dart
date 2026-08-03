import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart'; // เพิ่ม import ตัวใหม่
import '../../models/product_model.dart'; // เพิ่ม import model
import '../auth/login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final ProductService productService = ProductService(); // สร้างตัวแปรเรียกใช้

    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopMe - Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),

      body: StreamBuilder<List<Product>>(
        stream: productService.getProducts(), // เปิดท่อรับข้อมูลจาก Firestore
        builder: (context, snapshot) {
          // กรณีที่ 1: กำลังโหลดข้อมูลอยู่
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // กรณีที่ 2: เกิด error ระหว่างดึงข้อมูล
          if (snapshot.hasError) {
            return Center(child: Text('เกิดข้อผิดพลาด: ${snapshot.error}'));
          }

          // กรณีที่ 3: ไม่มีสินค้าเลย (Firestore ว่างเปล่า)
          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text('ยังไม่มีสินค้า'));
          }

          // กรณีที่ 4: มีข้อมูล แสดงผลเป็น Grid 2 คอลัมน์
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // 2 คอลัมน์
              childAspectRatio: 0.7,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return _ProductCard(product: product); // ส่งไปวาดใน widget ย่อย
            },
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // รูปสินค้า (ถ้าไม่มี imageUrl แสดงกล่องเทาแทน)
          Expanded(
            child: product.imageUrl.isNotEmpty
                ? Image.network(product.imageUrl, fit: BoxFit.cover, width: double.infinity)
                : Container(color: Colors.grey[300]),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis, // ตัดข้อความยาวเกินด้วย ...
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.price.toStringAsFixed(0)} บาท',
                  style: const TextStyle(color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}