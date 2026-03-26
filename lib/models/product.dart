// lib/models/product.dart
import 'package:flutter/material.dart';

enum StockLevel { outOfStock, low, available }

class Product {
  final String id;
  final String name;
  final String subtitle;
  final String category;
  final double price;
  int stock;
  final String description;
  final String ingredients;
  final String benefits;
  final String skinType;
  final String imagePath; 
  final String brand;
  final int usageTime;
  final bool isPopular;

  Product({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
    required this.price,
    required this.stock,
    required this.description,
    required this.ingredients,
    required this.benefits,
    required this.skinType,
    required this.imagePath, 
    required this.brand,
    this.usageTime = 15,
    this.isPopular = false,
  });

  bool get isAvailable => stock > 0;

  StockLevel get stockLevel {
    if (stock == 0) return StockLevel.outOfStock;
    if (stock <= 2) return StockLevel.low;
    return StockLevel.available;
  }

  String get stockStatus {
    switch (stockLevel) {
      case StockLevel.outOfStock:
        return 'สินค้าหมด';
      case StockLevel.low:
        return 'เหลือน้อย';
      case StockLevel.available:
        return 'พร้อมจำหน่าย';
    }
  }

  Color get stockColor {
    switch (stockLevel) {
      case StockLevel.outOfStock:
        return Colors.red;
      case StockLevel.low:
        return Colors.orange;
      case StockLevel.available:
        return Colors.green;
    }
  }

  @override
  String toString() => '$name ($category) - $price THB, stock: $stock';
  
  static List<Product> getSampleProducts() {
    return [
      Product(
        id: 'mask001',
        name: 'Whitening',
        subtitle: 'สูตรกระจ่างใส',
        category: 'ผิวขาว',
        price: 30,
        stock: 8,
        description: 'แผ่นมาส์กเพื่อผิวกระจ่างใสอย่างอ่อนโยน เหมาะสำหรับผู้ที่ต้องการผิวขาวใส',
        ingredients: 'Vitamin C, Arbutin, Niacinamide',
        benefits: 'ลดจุดด่างดำ, ผิวกระจ่างใส, ลดการสร้างเมลานิน',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/whitening.jpeg',
        brand: 'BanoBagi',
        usageTime: 20,
        isPopular: true,
      ),
      Product(
        id: 'mask002',
        name: 'Cica',
        subtitle: 'สูตรแพ้ง่าย',
        category: 'ผิวแพ้ง่าย',
        price: 30,
        stock: 12,
        description: 'แผ่นมาส์กสำหรับผิวบอบบาง แพ้ง่าย ช่วยให้ผิวชุ่มชื้นและสงบ',
        ingredients: 'vitamin A, Panthenol, Hyaluronic Acid',
        benefits: 'บรรเทาการอักเสบ, เพิ่มความชุ่มชื้น, ลดการระคายเคือง',
        skinType: 'ผิวแพ้ง่าย, ผิวบอบบาง',
        imagePath: 'assets/images/cica.jpeg',
        brand: 'BanoBagi',
        usageTime: 15,
      ),
      Product(
        id: 'mask003',
        name: 'Collagen',
        subtitle: 'สูตรลดริ้วรอย',
        category: 'แอนติเอจจิ้ง',
        price: 30,
        stock: 6,
        description: 'แผ่นมาส์กคอลลาเจนเพื่อเพิ่มความยืดหยุ่นและลดริ้วรอย',
        ingredients: 'Marine Collagen, Jeju Cherrt Blossom, Vitamin E',
        benefits: 'ลดริ้วรอย, เพิ่มความยืดหยุ่น, กระชับรูขุมขน',
        skinType: 'ผิวแห้ง, ผิวแก่',
        imagePath: 'assets/images/vita.jpeg',
        brand: 'BanoBagi',
        usageTime: 25,
        isPopular: true,
      ),
      Product(
        id: 'mask004',
        name: 'hydrating',
        subtitle: 'สูตรเติมความชุ่มชื้น',
        category: 'ความชุ่มชื้น',
        price: 50,
        stock: 10,
        description: 'แผ่นมาส์กไฮยาลูรอนิคแอซิดเข้มข้น เติมความชุ่มชื้นลึกถึงชั้นผิว',
        ingredients: 'Hyaluronic Acid, Ceramides, Glycerin,vitamin E',
        benefits: 'เติมความชุ่มชื้นเข้มข้น, ผิวเรียบเนียน, ลดความแห้งกร้าน',
        skinType: 'ผิวแห้ง, ผิวขาดน้ำ',
        imagePath: 'assets/images/hya.jpeg',
        brand: 'BanoBagi',
        usageTime: 20,
      ),
      Product(
        id: 'mask005',
        name: 'Brightening',
        subtitle: 'สูตรผิวสว่าง',
        category: 'ผิวขาว',
        price: 50,
        stock: 5,
        description: 'แผ่นมาส์กวิตามินซีเข้มข้น เพื่อผิวสว่างใสและลดจุดด่างดำ',
        ingredients: 'Vitamin B, Glutathione, Kojic Acid',
        benefits: 'ผิวสว่างใส, ลดจุดด่างดำ, ต้านอนุมูลอิสระ',
        skinType: 'ผิวคล้ำ, ผิวมีรอยดำ',
        imagePath: 'assets/images/brightening.jpeg',
        brand: 'BanoBagi',
        usageTime: 18,
        isPopular: true,
      ),
      Product(
        id: 'mask006',
        name: 'Acne',
        subtitle: 'สูตรลดสิว',
        category: 'ผิวบอบบาง',
        price: 50,
        stock: 0,
        description: 'แผ่นมาส์กประโลมผิวเป็นสิว ช่วยลดเลือนรอยดำรอยแดง',
        ingredients: 'Anti-Sebum P, Jeju Spring Water',
        benefits: 'ดูแลผิวระคายเคือง, ลดสิว, ลดรอยดำรอยแดง',
        skinType: 'ผิวบอบบาง, ผิวเป็นสิว',
        imagePath: 'assets/images/ance.jpeg',
        brand: 'BanoBagi',
        usageTime: 15,
      ),
      Product(
        id: 'mask007',
        name: 'White Gloss',
        subtitle: 'สูตรผิวฉ่ำ',
        category: 'ผิวโกลวเล่นแสง',
        price: 50,
        stock: 9,
        description: 'แผ่นมาส์กผิวกลาสสกิน แบบสาวเกาหลี ช่วยเตรียมผิวก่อนแต่งหน้า เมคอัพติดทน',
        ingredients: 'Jeju Beet Root, Ceramide, Vitamin E',
        benefits: 'ให้ความชุ่มชื้น, อัพผิวกระจ่างใส, ไม่ทำลายเกราะป้องกันผิว',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/whitegloss.jpeg',
        brand: 'BanoBagi',
        usageTime: 20,
      ),
      Product(
        id: 'mask008',
        name: 'Relaxing',
        subtitle: 'สูตรรีแล็กซ์ซิ่ง',
        category: 'ทรีตเม้นท์ผิว',
        price: 50,
        stock: 4,
        description: 'แผ่นมาส์กอาหารผิว บำรุงลึก ปลอบประโลมผิวที่เหนื่อยล้า',
        ingredients: 'Hya, Licorice, Jeju Aloe',
        benefits: 'ทำความสะอาดลึก, ดูดซับความมัน, กระชับรูขุมขน',
        skinType: 'ผิวมัน, ผิวผสม',
        imagePath: 'assets/images/relaxing.jpeg',
        brand: 'BanoBagi',
        usageTime: 12,
      ),
      Product(
        id: 'mask009',
        name: 'Sleeping',
        subtitle: 'สูตรเข้มข้น',
        category: 'บำรุงเข้มข้น',
        price: 60,
        stock: 7,
        description: 'แผ่นมาส์กบำรุงเข้มข้นสำหรับใช้ก่อนนอน เพื่อผิวสวยตื่นมา',
        ingredients: 'Retinol, Madecassoside, Jeju Volcanic Cluster',
        benefits: 'บำรุงเข้มข้น, คืนความสดใส, ซ่อมแซมผิว',
        skinType: 'ผิวแห้ง',
        imagePath: 'assets/images/sleep.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask010',
        name: 'Lifting',
        subtitle: 'สูตรลดริ้วรอย',
        category: 'แอนติเอจจิ้ง',
        price: 50,
        stock: 6,
        description: 'แผ่นมาส์กเปปไทด์เพื่อเพิ่มความเต่งตึงและเรียบเนียนขึ้น',
        ingredients: 'Marine Collagen, Jeju Cherrt Blossom, Vitamin E',
        benefits: 'ลดริ้วรอย, คืนความอ่อนเยาว์, ผิวดูกระชับ',
        skinType: 'ผิวกระชับ, ผิวแก่',
        imagePath: 'assets/images/lifting.jpeg',
        brand: 'BanoBagi',
        usageTime: 25,
        isPopular: true,
      ),
      Product(
        id: 'mask011',
        name: 'Wake Up & Cooling',
        subtitle: 'สูตรเย็น',
        category: 'ป้องกันปลอบประโลม',
        price: 50,
        stock: 8,
        description: 'แผ่นมาส์กสูตรเย็น ปลอบประโลมผิวหลังทำเลเซอร์หรือโดนแดด',
        ingredients: 'Witch Hazel, Vitamin E, Jeju Red Pine',
        benefits: 'ปกป้องปลอบประโลมผิว, ลดความมัน, ลดอุณหภูมิผิว',
        skinType: 'ผิวที่ต้องรับมือหลังทำเลเซอร์หรือโดนแดด',
        imagePath: 'assets/images/cool.jpeg',
        brand: 'BanoBagi',
        usageTime: 20,
      ),
      Product(
        id: 'mask012',
        name: 'Hangover',
        subtitle: 'เฉพาะจุด',
        category: 'ปัญหาเฉพาะจุด',
        price: 70,
        stock: 2,
        description: 'แผ่นมาส์กสำหรับผิวแฮงค์ ไม่ค่อยได้บำรุง ใช้ผิวหนักกว่าการพักผ่อน สำหรับคนที่แต่งหน้าบ่อย ผิวไม่ได้หายใจ และชอบดืื่มชา กาแฟ แอลกอฮอล์',
        ingredients: 'Heartleaf, Jeju Sea Kelps, Vitamin E',
        benefits: 'ฟื้นบำรุง, ปรับสมดุลย์, ผิวแฮงค์ Error ฮอร์โมนสวิง',
        skinType: 'ผิวที่ต้องการฟื้นบำรุง',
        imagePath: 'assets/images/hangover.jpeg',
        brand: 'BanoBagi',
        usageTime: 15,
      ),
      Product(
        id: 'mask013',
        name: 'White & Glow',
        subtitle: 'สูตรผิวหมองคล้ำ',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'เผยผิวกระจ่างใส โกลว์กลาสสกินแบบเกาหลี',
        ingredients: 'Pro Vitamin, Vit C, Transamin',
        benefits: 'ผิวกระจ่างใส, ลดเลือนจุดด่างดำ, เผยผิวฉ่ำวาว',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/swg.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask014',
        name: 'White & Youth',
        subtitle: 'สูตรผิวกระจ่างใส',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'อัพผิวกระจ่างใส ย้อนวัยให้ดูอ่อนเยาว์ ช่วยเสริมเส้นใยคอลลาเจนให้ผิว',
        ingredients: 'Ectoin, Snow Mushroom',
        benefits: 'ผิวกระจ่างใส, ผิวเรียบเนียน, กระชับ เด้งฟู',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/sw4.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask015',
        name: 'Whitening',
        subtitle: 'สูตรผิวกระจ่างใส',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'ฟื้นบำรุงผิวหมองคล้ำ ลดเลือนจุดด่างดำและรอยสิวออย่างตรงจุด',
        ingredients: 'Ginkgo Plus, Vit C',
        benefits: 'ฟื้นบำรุงผิวหมองคล้ำ, ลดเลือนจุดด่างดำ, รอยสิว',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/sw.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask016',
        name: 'White & Aqua',
        subtitle: 'สูตรผิวแห้งขาดน้ำ',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'เติมความชุ่มชื้นให้ผิวแห้งขาดน้ำอย่างล้ำลึก พร้อมฟื้นบำรุงผิวที่อ่อนล้าให้กลับมาสดใส',
        ingredients: 'Hyaluronic Acid, Ceramide, Panthenol',
        benefits: 'เติมความชุ่มชื้น, ฟื้นบำรุงผิวอ่อนล้า, ผิวดูสุขภาพดี',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/swhite.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask017',
        name: 'Acne',
        subtitle: 'สูตรสิว',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'ลดเลือนรอยสิว พร้อมปลอบประโลมผิวที่เป็นสิวให้ดูสุขภาพดี',
        ingredients: 'Salicylic Acid, Tea Tree, Centella Asiatica',
        benefits: 'ลดเลือนรอยสิว, ปลอบประโลมผิว, ผิวดูสุขภาพดี',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/sacne.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask018',
        name: 'Bio & Lacto',
        subtitle: 'สูตรผิวสมดุล',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'ปรับสมดุลผิวให้แข็งแรง พร้อมฟื้นบำรุงผิวให้ดูสุขภาพดี',
        ingredients: 'Probiotics, Lactobacillus, Bifida Ferment Lysate',
        benefits: 'ปรับสมดุลผิว, ฟื้นบำรุงผิวแข็งแรง, ผิวดูสุขภาพดี',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/bio.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask019',
        name: 'Caffeine',
        subtitle: 'สูตรผิวสดชื่น',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'ปลุกผิวให้สดชื่น พร้อมฟื้นบำรุงผิวที่เหนื่อยล้าให้กลับมาสดใส',
        ingredients: 'Caffeine, Green Tea, Vitamin E',
        benefits: 'ปลุกผิวให้สดชื่น, ฟื้นบำรุงผิวเหนื่อยล้า, ผิวดูสุขภาพดี',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/scoffee.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
      Product(
        id: 'mask020',
        name: 'White & Pore',
        subtitle: 'สูตรรูขุมขนกระชับ',
        category: 'Sleeping Mask',
        price: 59,
        stock: 1,
        description: 'กระชับรูขุมขน พร้อมฟื้นบำรุงผิวให้ดูเรียบเนียน',
        ingredients: 'Niacinamide, Witch Hazel, Zinc PCA',
        benefits: 'กระชับรูขุมขน, ฟื้นบำรุงผิวเรียบเนียน, ผิวดูสุขภาพดี',
        skinType: 'ทุกสภาพผิว',
        imagePath: 'assets/images/swhite2.jpeg',
        brand: 'BanoBagi',
        usageTime: 30,
      ),
    ];
  }
}