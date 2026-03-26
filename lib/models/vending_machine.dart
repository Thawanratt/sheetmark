// lib/models/vending_machine.dart

import 'product.dart';

class VendingMachine {
  List<Product> products;
  double balance = 0.0;
  bool isWorking = true;
  String lastErrorMessage = '';
  DateTime? lastMaintenanceDate;

  // Payment methods
  final List<int> acceptedCoins = [1, 5, 10];
  final List<int> acceptedBills = [20, 50, 100, 500, 1000];

  // Change availability (จำนวนเหรียญ/แบงค์)
  Map<int, int> changeInventory = {
    1: 100,
    5: 50,
    10: 20,
    20: 10,
    50: 5,
    100: 3,
  };

  VendingMachine({
    required this.products,
    this.lastMaintenanceDate,
  }) {
    lastMaintenanceDate ??= DateTime.now().subtract(const Duration(days: 30));
  }

  static VendingMachine sample() {
    return VendingMachine(
      products: Product.getSampleProducts(),
      lastMaintenanceDate: DateTime.now().subtract(const Duration(days: 15)),
    );
  }

  // Find product by ID (safe version)
  Product? findById(String id) {
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get products by category
  List<Product> getProductsByCategory(String category) =>
      products.where((p) => p.category == category).toList();

  // Get popular products
  List<Product> getPopularProducts() =>
      products.where((p) => p.isPopular).toList();

  // Get available products
  List<Product> getAvailableProducts() =>
      products.where((p) => p.isAvailable).toList();

  // Get unique categories
  List<String> getCategories() =>
      products.map((p) => p.category).toSet().toList();

  bool canSelect(Product p) => isWorking && p.isAvailable;

  // Insert money
  bool insertMoney(int amount) {
    if (!isWorking) return false;
    if (acceptedCoins.contains(amount) || acceptedBills.contains(amount)) {
      balance += amount;
      return true;
    }
    return false;
  }

  // Check if can make change
  bool canMakeChange(double changeAmount) {
    int remaining = changeAmount.round();
    Map<int, int> tempInventory = Map.from(changeInventory);

    // ✅ แก้ไขให้วนลูปเฉพาะเหรียญ
    for (int denom in [10, 5, 1]) {
      if (remaining >= denom && tempInventory[denom]! > 0) {
        int needed = remaining ~/ denom;
        int available = tempInventory[denom]!;
        int used = needed > available ? available : needed;
        remaining -= used * denom;
        tempInventory[denom] = tempInventory[denom]! - used;
      }
    }
    return remaining == 0;
  }

  // Refund balance
  Map<int, int> refund() {
    Map<int, int> refundCoins = _makeChange(balance);
    balance = 0.0;
    return refundCoins;
  }

  // Complete purchase
  PurchaseResult completePurchase(Product p) {
    if (!isWorking) {
      throw VendingException('เครื่องขัดข้อง ไม่สามารถทำรายการได้');
    }
    if (balance < p.price) {
      throw VendingException(
          'ยอดเงินไม่เพียงพอ ต้องการ ${(p.price - balance).toStringAsFixed(2)} บาท');
    }
    if (!p.isAvailable) {
      throw VendingException('สินค้าหมด');
    }

    double changeAmount = balance - p.price;

    // ตรวจสอบเงินทอนอีกครั้งก่อนทำการทอนเงิน
    if (changeAmount > 0 && !canMakeChange(changeAmount)) {
      throw VendingException('ไม่สามารถทอนเงินได้ กรุณาใส่เงินพอดี');
    }

    // Deduct stock
    p.stock = (p.stock - 1).clamp(0, 9999);

    // Make change
    Map<int, int> changeCoins = _makeChange(changeAmount);

    balance = 0.0;

    return PurchaseResult(
      success: true,
      product: p,
      changeAmount: changeAmount,
      changeCoins: changeCoins,
      timestamp: DateTime.now(),
    );
  }

  // Private method: calculate change
  Map<int, int> _makeChange(double amount) {
    Map<int, int> change = {};
    Map<int, int> tempInventory = Map.from(changeInventory);
    int remaining = amount.round();
    
    // ✅ แก้ไขให้วนลูปเฉพาะเหรียญ
    for (int denom in [10, 5, 1]) {
      if (remaining >= denom && tempInventory.containsKey(denom) && tempInventory[denom]! > 0) {
        int needed = remaining ~/ denom;
        int available = tempInventory[denom]!;
        int used = needed > available ? available : needed;

        if (used > 0) {
          change[denom] = used;
          remaining -= used * denom;
          // อัปเดต inventory ของตู้
          changeInventory[denom] = changeInventory[denom]! - used;
        }
      }
    }
    return change;
  }

  // Machine diagnostics
  bool needsMaintenance() {
    if (lastMaintenanceDate == null) return true;
    return DateTime.now().difference(lastMaintenanceDate!).inDays > 60;
  }

  double getOverallStock() {
    if (products.isEmpty) return 0.0;
    int totalStock = products.fold(0, (sum, p) => sum + p.stock);
    int maxStock = products.length * 15;
    return totalStock / maxStock;
  }

  List<Product> getLowStockProducts() =>
      products.where((p) => p.stock <= 2).toList();

  void simulateError(String message) {
    isWorking = false;
    lastErrorMessage = message;
  }

  void resetError() {
    isWorking = true;
    lastErrorMessage = '';
  }
}

// Purchase result
class PurchaseResult {
  final bool success;
  final Product product;
  final double changeAmount;
  final Map<int, int> changeCoins;
  final DateTime timestamp;

  PurchaseResult({
    required this.success,
    required this.product,
    required this.changeAmount,
    required this.changeCoins,
    required this.timestamp,
  });

  String get changeDescription {
    if (changeAmount == 0) return 'ไม่มีเงินทอน';

    List<String> descriptions = [];
    changeCoins.keys.toList()
      ..sort((b, a) => a.compareTo(b))
      ..forEach((denom) {
        int count = changeCoins[denom]!;
        if (count > 0) {
          descriptions.add('$denom บาท จำนวน $count เหรียญ'); // ✅ แก้ไขคำว่า 'เหรียญ/ใบ' เป็น 'เหรียญ'
        }
      });

    return descriptions.join(', ');
  }
}

// Custom exception
class VendingException implements Exception {
  final String message;
  VendingException(this.message);

  @override
  String toString() => message;
}