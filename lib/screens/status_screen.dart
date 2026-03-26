// lib/screens/status_screen.dart

import 'package:flutter/material.dart';
import 'dart:async';
import 'collect_screen.dart';
import '../models/vending_machine.dart';
import '../models/product.dart';

class StatusScreen extends StatefulWidget {
  final PurchaseResult purchaseResult;

  const StatusScreen({super.key, required this.purchaseResult});

  @override
  _StatusScreenState createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  String statusMessage = 'กำลังทำรายการ...';
  bool isSuccess = false;

  @override
  void initState() {
    super.initState();
    _processTransaction();
  }

  void _processTransaction() {
    // จำลองการทำรายการ
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          isSuccess = widget.purchaseResult.success;
          if (isSuccess) {
            statusMessage = 'ทำรายการสำเร็จ! โปรดรอรับสินค้า';
            // เปลี่ยนหน้าจอไป CollectScreen โดยอัตโนมัติหลังจากนั้น
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CollectScreen(
                      purchaseResult: widget.purchaseResult,
                    ),
                  ),
                );
              }
            });
          } else {
            statusMessage = 'การชำระเงินล้มเหลว';
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: isSuccess
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 100,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    statusMessage,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8E24AA)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    statusMessage,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8E24AA),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}