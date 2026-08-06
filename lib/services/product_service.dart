import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final CollectionReference _productsRef =
      FirebaseFirestore.instance.collection('products');
  // อ้างอิงถึง collection ชื่อ "products" ใน Firestore

  // ดึงรายการสินค้าทั้งหมด แบบ real-time (อัพเดตอัตโนมัติถ้าข้อมูลเปลี่ยน)
  Stream<List<Product>> getProducts() {
    return _productsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

    Stream<List<Product>> getFlashSaleProducts() {
    return _productsRef
        .where('isFlashSale', isEqualTo: true) // กรองเฉพาะ isFlashSale = true
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }
}