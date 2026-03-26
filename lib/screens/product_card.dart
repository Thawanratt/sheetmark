// lib/screens/product_card.dart
import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final bool isCompact;
  final bool showStock;
  final bool isSelected;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onTap,
    this.isCompact = false,
    this.showStock = false,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: product.isAvailable ? onTap : null,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: Color(0xFF8E24AA), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? Color(0xFF8E24AA).withOpacity(0.3)
                  : Colors.black.withOpacity(0.08),
              spreadRadius: isSelected ? 2 : 1,
              blurRadius: isSelected ? 8 : 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageSection(),
                Flexible(child: _buildInfoSection()), 
              ],
            ),
            _buildOverlays(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: EdgeInsets.all(8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _getCategoryColor().withOpacity(0.1),
                      _getCategoryColor().withOpacity(0.2),
                    ],
                  ),
                ),
              ),
              Hero(
              tag: 'product-${product.id}',
              child: SizedBox( 
                width: double.infinity,
                height: double.infinity,
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.cover, 
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: Icon(
                          Icons.face_retouching_natural,
                          size: isCompact ? 24 : 32,
                          color: _getCategoryColor(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ชื่อสินค้า
          Text(
            product.name,
            style: TextStyle(
              fontSize: isCompact ? 12 : 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4A148C),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2),

          /// subtitle
          Text(
            product.subtitle,
            style: TextStyle(
              fontSize: isCompact ? 10 : 11,
              color: Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          /// skinType
          if (!isCompact && product.skinType.isNotEmpty) ...[
            SizedBox(height: 4),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getCategoryColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                product.skinType,
                style: TextStyle(
                  fontSize: 8,
                  color: _getCategoryColor(),
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],

          SizedBox(height: 8),

          /// ราคา + แถบฮิต
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${product.price} ฿',
                style: TextStyle(
                  fontSize: isCompact ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8E24AA),
                ),
              ),
              if (product.isPopular)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, size: 8, color: Colors.white),
                      SizedBox(width: 1),
                      Text(
                        'ฮิต',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          /// สต็อก
          if (showStock) ...[
            SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: product.stockColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 4),
                Text(
                  product.stockStatus,
                  style: TextStyle(
                    fontSize: 9,
                    color: product.stockColor,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Spacer(),
                Text(
                  'คงเหลือ ${product.stock}',
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverlays() {
    return Stack(
      children: [
        if (!product.isAvailable)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.remove_shopping_cart,
                      color: Colors.white,
                      size: isCompact ? 24 : 32,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'สินค้าหมด',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isCompact ? 12 : 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (product.isAvailable && product.stock <= 2)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'เหลือน้อย',
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        if (product.isPopular && product.isAvailable && !isCompact)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, size: 10, color: Colors.white),
                  SizedBox(width: 2),
                  Text(
                    'แนะนำ',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (isSelected)
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Color(0xFF8E24AA),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }


Color _getCategoryColor() {
  switch (product.category) {
    case 'ผิวขาว':
      return Color(0xFFFFEB3B);
    case 'แอนติเอจจิ้ง':
      return Color(0xFF9C27B0);
    case 'ผิวแพ้ง่าย':
      return Color(0xFFE91E63);
    case 'ความชุ่มชื้น':
      return Color(0xFF2196F3);
    case 'ผิวบอบบาง':
      return Color(0xFF90A4AE); 
    case 'ผิวโกลวเล่นแสง':
      return Color(0xFFFFD700);
    case 'ทรีตเม้นท์ผิว':
      return Color(0xFFBA68C8);
    case 'ป้องกันปลอบประโลม':
      return Color(0xFF536DFE); 
    case 'Sleeping Mask':
      return Color(0xFF6A1B9A);
    case 'บำรุงเข้มข้น':
      return Color(0xFF4CAF50);
    case 'ปัญหาเฉพาะจุด':
      return Color(0xFF8B4513);
    default:
      return Color(0xFF8E24AA);
  }
}
}