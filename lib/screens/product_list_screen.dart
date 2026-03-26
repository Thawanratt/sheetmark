// lib/screens/product_list_screen.dart
import 'package:flutter/material.dart';
import '../models/vending_machine.dart';
import '../models/product.dart';
import 'product_card.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  final VendingMachine machine;
  final String? selectedCategory;

  const ProductListScreen({
    Key? key,
    required this.machine,
    this.selectedCategory,
  }) : super(key: key);

  @override
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<String> categories = [];
  String searchQuery = '';
  String selectedPriceRange = 'ทั้งหมด';
  bool showAvailableOnly = false;

  final List<String> priceRanges = [
    'ทั้งหมด',
    '0-30 บาท',
    '31-50 บาท',
    '51-100 บาท'
  ];

  @override
  void initState() {
    super.initState();
    categories = ['ทั้งหมด'] + widget.machine.getCategories();
    _tabController = TabController(
      length: categories.length,
      vsync: this,
      initialIndex: widget.selectedCategory != null 
        ? categories.indexOf(widget.selectedCategory!) 
        : 0,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('เลือกแผ่นมาส์ก'),
        backgroundColor: Color(0xFF8E24AA),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.tune),
            onPressed: _showFilterDialog,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(100),
          child: Column(
            children: [
              _buildSearchBar(),
              _buildTabBar(),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: categories.map((category) => _buildProductGrid(category)).toList(),
      ),
      bottomNavigationBar: _buildBottomInfo(),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        onChanged: (value) => setState(() => searchQuery = value),
        decoration: InputDecoration(
          hintText: 'ค้นหาแผ่นมาส์ก...',
          prefixIcon: Icon(Icons.search, color: Color(0xFF8E24AA)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Color(0xFF8E24AA),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        labelStyle: TextStyle(fontWeight: FontWeight.bold),
        tabs: categories.map((category) => Tab(text: category)).toList(),
      ),
    );
  }

  Widget _buildProductGrid(String category) {
    List<Product> products = _getFilteredProducts(category);

    if (products.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      padding: EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            onTap: () => _navigateToProductDetail(product),
            showStock: true,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'ไม่พบสินค้าที่ตรงตามเงื่อนไข',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'ลองเปลี่ยนคำค้นหาหรือตัวกรอง',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => setState(() {
              searchQuery = '';
              selectedPriceRange = 'ทั้งหมด';
              showAvailableOnly = false;
            }),
            child: Text('ล้างตัวกรอง'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInfo() {
    final availableCount = widget.machine.getAvailableProducts().length;
    final totalCount = widget.machine.products.length;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.inventory_2, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text(
                  'พร้อมจำหน่าย $availableCount/$totalCount',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.payment, size: 16, color: Color(0xFF8E24AA)),
                SizedBox(width: 4),
                Text(
                  'รับชำระหลายช่องทาง',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Product> _getFilteredProducts(String category) {
    List<Product> products = category == 'ทั้งหมด' 
      ? widget.machine.products 
      : widget.machine.getProductsByCategory(category);

    // Search filter
    if (searchQuery.isNotEmpty) {
      products = products.where((p) =>
        p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
        p.subtitle.toLowerCase().contains(searchQuery.toLowerCase()) ||
        p.description.toLowerCase().contains(searchQuery.toLowerCase())
      ).toList();
    }

    // Price filter
    if (selectedPriceRange != 'ทั้งหมด') {
      products = products.where((p) {
        switch (selectedPriceRange) {
          case '0-30 บาท':
            return p.price <= 30;
          case '31-50 บาท':
            return p.price >= 31 && p.price <= 50;
          case '51-100 บาท':
            return p.price >= 51 && p.price <= 100;
          default:
            return true;
        }
      }).toList();
    }

    if (showAvailableOnly) {
      products = products.where((p) => p.isAvailable).toList();
    }
    // Sort by stock (available first), then by popularity, then by price
    products.sort((a, b) {
      if (a.isAvailable && !b.isAvailable) return -1;
      if (!a.isAvailable && b.isAvailable) return 1;
      if (a.isPopular && !b.isPopular) return -1;
      if (!a.isPopular && b.isPopular) return 1;
      return a.price.compareTo(b.price);
    });

    return products;
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ตัวกรองสินค้า',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A148C),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text('ช่วงราคา', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: priceRanges.map((range) {
                      return ChoiceChip(
                        label: Text(range),
                        selected: selectedPriceRange == range,
                        onSelected: (selected) {
                          setModalState(() {
                            selectedPriceRange = range;
                          });
                        },
                        selectedColor: Color(0xFF8E24AA).withOpacity(0.3),
                        labelStyle: TextStyle(
                          color: selectedPriceRange == range 
                            ? Color(0xFF4A148C) 
                            : Colors.grey[700],
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 16),
                  CheckboxListTile(
                    title: Text('แสดงเฉพาะสินค้าพร้อมจำหน่าย'),
                    value: showAvailableOnly,
                    onChanged: (value) {
                      setModalState(() {
                        showAvailableOnly = value ?? false;
                      });
                    },
                    activeColor: Color(0xFF8E24AA),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              selectedPriceRange = 'ทั้งหมด';
                              showAvailableOnly = false;
                            });
                          },
                          child: Text('ล้างตัวกรอง'),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {}); 
                            Navigator.pop(context);
                          },
                          child: Text('ใช้ตัวกรอง'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _navigateToProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          machine: widget.machine,
          product: product,
        ),
      ),
    ).then((_) => setState(() {})); 
  }
}