// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/vending_machine.dart';
import '../models/product.dart';
import 'product_list_screen.dart';
import 'help_screen.dart';
import 'product_card.dart';
import 'out_of_order_screen.dart';

class HomeScreen extends StatefulWidget {
  final VendingMachine machine;

  const HomeScreen({Key? key, required this.machine}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE1BEE7),
              Color(0xFFF8BBD9),
              Color(0xFFFFE0F0),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(),
                  _buildWelcomeSection(),
                  _buildPopularProducts(),
                  _buildCategoryGrid(),
                  _buildBottomActions(),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sheet Mask Vending',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A148C),
                ),
              ),
              Text(
                'อัตโนมัติ 24 ชม.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF7B1FA2),
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.help_outline, color: Color(0xFF4A148C), size: 28),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HelpScreen()),
                ),
              ),
              IconButton(
                icon: Icon(Icons.build_circle, color: Colors.deepOrange, size: 30),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OutOfOrderScreen()),
                ),
              ),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _formattedTime(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A148C),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.face_retouching_natural,
            size: 48,
            color: Color(0xFF8E24AA),
          ),
          SizedBox(height: 12),
          Text(
            'ยินดีต้อนรับสู่ตู้กดแผ่นมาส์กหน้า',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4A148C),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'เลือกแผ่นมาส์กที่เหมาะกับสภาพผิวของคุณ',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String value, String label, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPopularProducts() {
    final popularProducts = widget.machine.getPopularProducts().take(3).toList();
    
    if (popularProducts.isEmpty) return SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Icon(Icons.star, color: Colors.amber, size: 20),
              SizedBox(width: 4),
              Text(
                'สินค้าแนะนำ',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A148C),
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: popularProducts.length,
          itemBuilder: (context, index) {
            return ProductCard(
              product: popularProducts[index],
              onTap: () => _navigateToProductList(),
              isCompact: false,
            );
          },
        ),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    final categories = [
      {'name': 'ผิวขาว', 'icon': Icons.brightness_7, 'color': Color(0xFFFFEB3B)},
      {'name': 'แอนติเอจจิ้ง', 'icon': Icons.access_time_filled, 'color': Color(0xFF9C27B0)},
      {'name': 'ผิวแพ้ง่าย', 'icon': Icons.favorite, 'color': Color(0xFFE91E63)},
      {'name': 'ความชุ่มชื้น', 'icon': Icons.water_drop, 'color': Color(0xFF2196F3)},
      {'name': 'ผิวบอบบาง', 'icon': Icons.sentiment_satisfied, 'color': Color(0xFF90A4AE)},
      {'name': 'ผิวโกลวเล่นแสง', 'icon': Icons.star_border, 'color': Color(0xFFFFD700)},
      {'name': 'ทรีตเม้นท์ผิว', 'icon': Icons.spa, 'color': Color(0xFFBA68C8)},
      {'name': 'ป้องกันปลอบประโลม', 'icon': Icons.shield_outlined, 'color': Color(0xFF536DFE)},
      {'name': 'Sleeping Mask', 'icon': Icons.bedtime_outlined, 'color': Color(0xFF6A1B9A)},
      {'name': 'บำรุงเข้มข้น', 'icon': Icons.local_florist, 'color': Color(0xFF4CAF50)},
      {'name': 'ปัญหาเฉพาะจุด', 'icon': Icons.adjust, 'color': Color(0xFF8B4513)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'เลือกตามประเภท',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4A148C),
            ),
          ),
        ),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildCategoryCard(
                  category['name'] as String,
                  category['icon'] as IconData,
                  category['color'] as Color,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String name, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => _navigateToProductList(category: name),
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            SizedBox(height: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4A148C),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: Icon(Icons.shopping_bag),
              label: Text(
                'ดูสินค้าทั้งหมด',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              onPressed: () => _navigateToProductList(),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 25),
                backgroundColor: Color(0xFF8E24AA),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'พร้อมรับชำระด้วย เงินสด, พร้อมเพย์, บัตรเครดิต',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _navigateToProductList({String? category}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductListScreen(
          machine: widget.machine,
          selectedCategory: category,
        ),
      ),
    ).then((_) => setState(() {}));
  }

  String _formattedTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}