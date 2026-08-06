class Product {
  final String id; // รหัสเอกสารใน Firestore (ใช้อ้างอิงแต่ละสินค้า)
  final String name;
  final String description;
  final double price;
  final double? oldPrice; // ราคาก่อนลด
  final String imageUrl;
  final int stock; // จำนวนคงเหลือ
  final bool isFlashSale; // สินค้าเป็น Flash Sale หรือไม่

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.oldPrice,
    required this.imageUrl,
    required this.stock,
    this.isFlashSale = false, // ค่าเริ่มต้นเป็น false
  });

  // แปลงข้อมูลดิบจาก Firestore (Map) ให้กลายเป็น Product object
  factory Product.fromMap(String id, Map<String, dynamic> data) {
    return Product(
      id: id,
      name: data['name'] ?? '', // ถ้าไม่มีค่า ใช้ค่าว่างแทน กัน error
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      oldPrice: data['oldPrice'] != null ? (data['oldPrice']).toDouble() : null,
      imageUrl: data['imageUrl'] ?? '',
      stock: data['stock'] ?? 0,
      isFlashSale: data['isFlashSale'] ?? false,
    );
  }
}