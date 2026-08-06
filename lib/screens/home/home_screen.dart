import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart'; // เพิ่ม import ตัวใหม่
import '../../models/product_model.dart'; // เพิ่ม import model
import '../auth/login_screen.dart';

  class HomeScreen extends StatefulWidget {
    const HomeScreen({super.key});

    @override
    State<HomeScreen> createState() => _HomeScreenState();
  }

  class _HomeScreenState extends State<HomeScreen> {
    final AuthService _authService = AuthService();
    final ProductService _productService = ProductService();

    // ตัวควบคุมการเลื่อนของเมนูไอคอน (ผูกกับ ListView)
    final ScrollController _menuScrollController = ScrollController();
    double _scrollFraction = 0.0; // ตำแหน่งเลื่อนปัจจุบัน (0.0 = สุดซ้าย, 1.0 = สุดขวา)

    late final Stream<List<Product>> _productsStream;
    late final Stream<List<Product>> _flashSaleStream; // เพิ่มตัวแปรสำหรับ Flash Sale

    @override
    void initState() {
      super.initState();

      _productsStream = _productService.getProducts(); // เริ่มฟังข้อมูลสินค้าเมื่อหน้าเปิด
      _flashSaleStream = _productService.getFlashSaleProducts(); // เริ่มฟังข้อมูล Flash Sale เมื่อหน้าเปิด
      // ทุกครั้งที่เลื่อน ให้คำนวณตำแหน่งเป็นเปอร์เซ็นต์ใหม่
      _menuScrollController.addListener(() {
        final maxScroll = _menuScrollController.position.maxScrollExtent;
        if (maxScroll > 0) {
          setState(() {
            _scrollFraction = _menuScrollController.offset / maxScroll;
          });
        }
      });
    }

    @override
    void dispose() {
      _menuScrollController.dispose(); // คืนหน่วยความจำเมื่อปิดหน้า
      super.dispose();
    }

    @override
    Widget build(BuildContext context) {
  return Scaffold(
  backgroundColor: Colors.white,
  body: SafeArea(
    child: Column(
      children: [
        // ส่วนหัว: ช่องค้นหา + ไอคอนวงกลม
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // ช่องค้นหาทรงแคปซูล (ขยายเต็มพื้นที่ที่เหลือ)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(30), // โค้งมนเป็นแคปซูล
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: Colors.grey[500]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'ค้นหาสินค้า',
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            border: InputBorder.none, // ไม่มีเส้นขอบ TextField เอง
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 12),
              // ไอคอนวงกลม (แชท) - ยังไม่ผูก logic จริง
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.chat_bubble_outline, size: 20),
                  color: Colors.grey[700],
                  onPressed: () {
                    // TODO: เชื่อมฟีเจอร์แชททีหลัง
                  },
                ),
              ),
            ],
          ),
        ),

        // เมนูไอคอนกิจกรรมต่างๆ - Demo ก่อน รอเปลี่ยนเป็นไอคอนจริงทีหลัง
          Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              // ใช้ ListView แนวนอน แทน Row - เลื่อนได้ถ้าเนื้อหาเกินจอ
                SizedBox(
                height: 90,
                child: ListView(
                  controller: _menuScrollController, // ผูก controller เข้ากับ ListView นี้
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: const [
                    _MenuIconItem(icon: Icons.event_outlined, label: 'กิจกรรม'),
                    SizedBox(width: 20),
                    _MenuIconItem(icon: Icons.card_giftcard_outlined, label: 'คูปอง'),
                    SizedBox(width: 20),
                    _MenuIconItem(icon: Icons.local_shipping_outlined, label: 'ส่งฟรี'),
                    SizedBox(width: 20),
                    _MenuIconItem(icon: Icons.percent, label: 'ลดราคา'),
                    SizedBox(width: 20),
                    _MenuIconItem(icon: Icons.more_horiz, label: 'อื่นๆ'),
                    SizedBox(width: 20),
                    _MenuIconItem(icon: Icons.star_outline, label: 'แนะนำ'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Scrollbar แบบ Lazada - track เทาจาง + thumb เขียวไล่เฉดขยับตามตำแหน่งเลื่อน
              LayoutBuilder(
                builder: (context, constraints) {
                  const double trackWidth = 60; // ความกว้างทั้งแถบ (track)
                  const double thumbWidth = 24; // ความกว้างแท่งสี (thumb)
                  // คำนวณตำแหน่งซ้ายของ thumb จาก scrollFraction (0.0-1.0)
                  final double thumbLeft =
                      _scrollFraction * (trackWidth - thumbWidth);

                  return SizedBox(
                    width: trackWidth,
                    height: 4,
                    child: Stack(
                      children: [
                        // Track พื้นหลัง (เทาจาง เต็มความกว้าง)
                        Container(
                          width: trackWidth,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        // Thumb (แท่งสีเขียวไล่เฉด) ขยับตามตำแหน่งเลื่อน
                        Positioned(
                          left: thumbLeft,
                          child: Container(
                            width: thumbWidth,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF00C896), Color(0xFF6EEBB8)],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ส่วน ShopmeFlash Sale
        StreamBuilder<List<Product>>(
          stream: _flashSaleStream,
          builder: (context, snapshot) {
            final flashSaleProducts = snapshot.data ?? [];

            // ถ้ายังไม่มีสินค้า Flash Sale เลย ไม่ต้องแสดงส่วนนี้เลย
            if (flashSaleProducts.isEmpty) {
              return const SizedBox.shrink();
            }

              return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                // หัวข้อ + ปุ่ม More
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ShopmeFlash Sale',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () {
                          // TODO: เปิดหน้าดูสินค้า Flash Sale ทั้งหมด ทำในอนาคต
                        },
                        child: Row(
                          children: const [
                            Text('More', style: TextStyle(color: Colors.grey)),
                            Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // การ์ดสินค้า Flash Sale เลื่อนแนวนอน
                SizedBox(
                  height: 210, // กำหนดความสูงให้พอดีกับการ์ด
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: flashSaleProducts.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: _FlashSaleCard(product: flashSaleProducts[index]),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ),
            );
          },
        ),

        
        // ส่วนแสดงรายการสินค้า (ของเดิม ย้ายมาอยู่ใต้ช่องค้นหา)
        Expanded(
        child: StreamBuilder<List<Product>>(
        stream: _productsStream, // เปิดท่อรับข้อมูลจาก Firestore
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
            }, // ปิด builder callback ของ StreamBuilder
          ), // ปิด StreamBuilder(
        ), // ปิด Expanded(
          ], // ปิด children ของ Column
        ), // ปิด Column(
      ), // ปิด SafeArea(
    ); // ปิด Scaffold(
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

// widget ย่อย 1 ไอคอนเมนู (วงกลม + label ใต้ไอคอน)
class _MenuIconItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MenuIconItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64, // ขยายจาก 52 เป็น 64
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF00C896), size: 28), // เพิ่ม size ไอคอน
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)), // ขยายฟอนต์นิดหน่อย
      ],
    );
  }
}

// การ์ดสินค้า Flash Sale - แสดงแค่รูป + ราคา (ไม่มีชื่อสินค้า)
class _FlashSaleCard extends StatelessWidget {
  final Product product;

  const _FlashSaleCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150, // กำหนดความกว้างคงที่ให้การ์ด Flash Sale
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min, // ให้สูงพอดีเนื้อหา ไม่ยืดเกิน
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // รูปสินค้า
          SizedBox(
            height: 140,
            width: double.infinity,
            child: product.imageUrl.isNotEmpty
                ? Image.network(product.imageUrl, fit: BoxFit.cover)
                : Container(color: Colors.grey[200]),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ราคาลดแล้ว - ใช้สัญลักษณ์ ฿ แทนคำว่า "บาท" + ทศนิยม 2 ตำแหน่ง
                Text(
                  '฿${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF00C896),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                if (product.oldPrice != null)
                  Text(
                    '฿${product.oldPrice!.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}