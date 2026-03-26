// lib/main.dart

import 'package:flutter/material.dart';
import 'screens/startup_screen.dart'; 
import 'models/vending_machine.dart';

void main() {
  runApp(SheetMaskVendingApp());
}

class SheetMaskVendingApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final VendingMachine _machine = VendingMachine.sample();

    return MaterialApp(
      title: 'ตู้กดแผ่นมาส์กหน้าอัตโนมัติ',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        primaryColor: Color(0xFF8E24AA),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF8E24AA),
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF8E24AA),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.pink,
        ).copyWith(
          secondary: Color(0xFFBA68C8),
          background: Color(0xFFF8BBD9),
        ),
      ),
      home: StartupScreen(machine: _machine), 
      debugShowCheckedModeBanner: false,
    );
  }
}