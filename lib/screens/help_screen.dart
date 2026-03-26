// lib/screens/help_screen.dart
import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  final List<String> steps = const [
    "เลือกสินค้าแผ่นมาร์คหน้าที่ต้องการ",
    "กดปุ่มยืนยัน",
    "เลือกวิธีชำระเงิน: เงินสด / พร้อมเพย์ / บัตร",
    "ใส่เงินให้ครบตามราคาสินค้า",
    "รอรับสินค้า และเงินทอน (ถ้ามี)",
    "หากเครื่องมีปัญหา จะมีข้อความแสดงบนหน้าจอ",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("คู่มือการใช้งาน")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView.separated(
          itemCount: steps.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return Text(
              "${index + 1}. ${steps[index]}",
              style: const TextStyle(fontSize: 16, height: 1.5),
            );
          },
        ),
      ),
    );
  }
}