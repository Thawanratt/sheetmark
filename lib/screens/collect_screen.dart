// lib/screens/collect_screen.dart
import 'package:flutter/material.dart';
import '../models/vending_machine.dart';
import '../models/product.dart';

class CollectScreen extends StatelessWidget {
  final PurchaseResult purchaseResult;

  const CollectScreen({super.key, required this.purchaseResult});

  @override
  Widget build(BuildContext context) {
    final product = purchaseResult.product;
    final changeAmount = purchaseResult.changeAmount;
    final changeDescription = purchaseResult.changeDescription;

    return Scaffold(
      appBar: AppBar(
        title: const Text("รับสินค้า"),
        backgroundColor: Colors.pink,
        automaticallyImplyLeading: false, // ไม่ให้ปุ่ม back
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shopping_bag,
                size: 100,
                color: Colors.pink,
                semanticLabel: 'Shopping Bag Icon',
              ),
              const SizedBox(height: 20),
              Text(
                "กรุณารับสินค้า: ${product.name}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (changeAmount > 0)
                Column(
                  children: [
                    Text(
                      "เงินทอน: ${changeAmount.toStringAsFixed(0)} บาท",
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      changeDescription,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ],
                )
              else
                const Text(
                  "ไม่มีเงินทอน",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "กลับสู่หน้าแรก",
                  style: TextStyle(fontSize: 18),
                ),
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}