// lib/screens/payment_screen.dart
import 'package:flutter/material.dart';
import 'dart:async';
import '../models/vending_machine.dart';
import '../models/product.dart';
import 'status_screen.dart';

class PaymentScreen extends StatefulWidget {
  final VendingMachine machine;
  final Product product;

  const PaymentScreen({
    Key? key,
    required this.machine,
    required this.product,
  }) : super(key: key);

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with TickerProviderStateMixin {
  String message = '';
  bool processing = false;
  String selectedPaymentMethod = 'cash';
  bool showQRCode = false;
  Timer? _qrTimer;
  Timer? _messageTimer;   // [FIX] เก็บ timer ของ message ไว้ cancel ได้
  int _qrTimeLeft = 60;
  bool _isNavigating = false; // [FIX] ป้องกัน navigate ซ้ำ

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  final Map<String, String> paymentMethods = {
    'cash': 'เงินสด',
    'qr': 'พร้อมเพย์ QR',
    'card': 'บัตรเครดิต/เดบิต',
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    _progressController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    _qrTimer?.cancel();
    _messageTimer?.cancel(); // [FIX] cancel message timer ตอน dispose
    super.dispose();
  }

  // [FIX] ใช้ _safeSetState แทน setState ทุกที่ — ป้องกัน setState หลัง dispose
  void _safeSetState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  // [FIX] แสดง message แล้วล้างอัตโนมัติ พร้อม cancel timer เก่าก่อนเสมอ
  void _showMessage(String msg, {Duration duration = const Duration(seconds: 2)}) {
    _messageTimer?.cancel();
    _safeSetState(() => message = msg);
    _messageTimer = Timer(duration, () {
      _safeSetState(() => message = '');
    });
  }

  Widget _buildSectionContainer({
    required Widget child,
    EdgeInsets? margin,
    EdgeInsets? padding,
    double? blurRadius,
  }) {
    return Container(
      margin: margin ?? const EdgeInsets.all(16),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: blurRadius ?? 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTitleRow(IconData icon, Color iconColor, String title) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4A148C),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = widget.machine.balance.toInt();
    final remaining =
        (widget.product.price - widget.machine.balance).clamp(0, 99999).toInt();
    final isPaymentComplete = balance >= widget.product.price;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('ชำระเงิน'),
        backgroundColor: const Color(0xFF8E24AA),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          // [FIX] ป้องกัน pop ระหว่าง navigate หรือ processing
          onPressed: (processing || _isNavigating)
              ? null
              : () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // [FIX] ส่วนบนเลื่อนได้ ส่วนล่าง (ปุ่มชำระ) ติดอยู่กับ bottom เสมอ
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildProductSummary(),
                  _buildPaymentStatus(balance, remaining, isPaymentComplete),
                  _buildPaymentMethodSelector(),
                  _buildPaymentInterface(),
                ],
              ),
            ),
          ),
          _buildBottomActions(isPaymentComplete),
        ],
      ),
    );
  }

  Widget _buildProductSummary() {
    return _buildSectionContainer(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              widget.product.imagePath,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              // [FIX] เพิ่ม loadingBuilder เพื่อแสดง placeholder ขณะโหลด
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[200],
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[200],
                  child: const Icon(
                    Icons.face_retouching_natural,
                    color: Color(0xFF8E24AA),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A148C),
                  ),
                ),
                Text(
                  widget.product.subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8E24AA).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.product.category,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8E24AA),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${widget.product.price} ฿',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8E24AA),
                ),
              ),
              Text(
                'คงเหลือ ${widget.product.stock}',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStatus(int balance, int remaining, bool isComplete) {
    // [FIX] clamp progress value ให้อยู่ใน 0.0–1.0 เสมอ ป้องกัน assert crash
    final progress =
        (balance / widget.product.price).clamp(0.0, 1.0);

    return _buildSectionContainer(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      blurRadius: 5,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ยอดเงินที่ใส่แล้ว',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              Text(
                '$balance ฿',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isComplete ? Colors.green : const Color(0xFF8E24AA),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress, // [FIX] ใช้ค่าที่ clamp แล้ว
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              isComplete ? Colors.green : const Color(0xFF8E24AA),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isComplete
                  ? Colors.green.withOpacity(0.1)
                  : Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isComplete ? Colors.green : Colors.orange,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isComplete ? Icons.check_circle : Icons.info_outline,
                  color: isComplete ? Colors.green : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isComplete
                        ? 'ยอดเงินครบแล้ว พร้อมรับสินค้า'
                        : 'เหลืออีก $remaining ฿ เพื่อชำระ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isComplete ? Colors.green : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(fontSize: 12, color: Colors.blue[700]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return _buildSectionContainer(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      blurRadius: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'เลือกวิธีชำระเงิน',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4A148C),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: paymentMethods.entries.map((entry) {
              final isSelected = selectedPaymentMethod == entry.key;
              final isLast = entry.key == 'card';
              return Expanded(
                child: GestureDetector(
                  onTap: (processing || _isNavigating)
                      ? null
                      : () {
                          _qrTimer?.cancel();
                          _safeSetState(() {
                            selectedPaymentMethod = entry.key;
                            showQRCode = false;
                            message = '';
                          });
                        },
                  child: Container(
                    margin: EdgeInsets.only(right: isLast ? 0 : 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF8E24AA)
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF8E24AA)
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _getPaymentIcon(entry.key),
                          color:
                              isSelected ? Colors.white : Colors.grey[600],
                          size: 20,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          entry.value,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInterface() {
    switch (selectedPaymentMethod) {
      case 'cash':
        return _buildCashInterface();
      case 'qr':
        return _buildQRInterface();
      case 'card':
        return _buildCardInterface();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCashInterface() {
    return _buildSectionContainer(
      blurRadius: 5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitleRow(
            Icons.monetization_on,
            const Color(0xFF4CAF50),
            'ใส่เหรียญ / ธนบัตร',
          ),
          const SizedBox(height: 16),
          const Text(
            'เหรียญ',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.machine.acceptedCoins
                .map((amount) => _buildCashButton(amount, Icons.circle))
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text(
            'ธนบัตร',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.machine.acceptedBills
                .map((amount) => _buildCashButton(amount, Icons.attach_money))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCashButton(int amount, IconData icon) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: processing ? _pulseAnimation.value : 1.0,
          child: ElevatedButton.icon(
            icon: Icon(icon, size: 16),
            label: Text('$amount ฿'),
            onPressed: processing ? null : () => _insertMoney(amount),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQRInterface() {
    // [FIX] คำนวณยอดที่ต้องชำระใหม่ทุกครั้งที่ build
    final amountDue =
        (widget.product.price - widget.machine.balance).clamp(0, 99999).toInt();

    return _buildSectionContainer(
      blurRadius: 5,
      child: Column(
        children: [
          _buildTitleRow(
            Icons.qr_code,
            const Color(0xFF2196F3),
            'ชำระผ่าน QR Code',
          ),
          const SizedBox(height: 16),
          if (!showQRCode) ...[
            Icon(Icons.qr_code_scanner, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'กดปุ่มด้านล่างเพื่อแสดง QR Code',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.qr_code),
              label: const Text('แสดง QR Code'),
              onPressed: _generateQRCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.qr_code,
                            size: 60, color: Colors.black87),
                        const SizedBox(height: 8),
                        Text(
                          'QR Code',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    // [FIX] แก้ typo "ฺฺ฿" → "฿" และใช้ amountDue ที่คำนวณไว้
                    'ยอดชำระ: $amountDue ฿',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2196F3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'เหลือเวลา: $_qrTimeLeft วินาที',
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'สแกน QR Code ด้วยแอปธนาคารของคุณ',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // ปุ่มจำลองการชำระ — กดแล้ว balance เพิ่มครบยอด
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: processing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                  processing ? 'กำลังยืนยัน...' : 'จำลองการสแกน QR',
                ),
                onPressed: (processing || _isNavigating)
                    ? null
                    : _simulateQRPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardInterface() {
    return _buildSectionContainer(
      blurRadius: 5,
      child: Column(
        children: [
          _buildTitleRow(
            Icons.credit_card,
            const Color(0xFF9C27B0),
            'บัตรเครดิต / เดบิต',
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              children: [
                const Icon(Icons.credit_card,
                    size: 60, color: Color(0xFF9C27B0)),
                const SizedBox(height: 12),
                Text(
                  'กรุณาใส่บัตรในช่องด้านล่าง',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.keyboard_arrow_down, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'ใส่บัตรที่นี่',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.payment),
            label: const Text('จำลองการชำระด้วยบัตร'),
            // [FIX] ป้องกันกดซ้ำระหว่างประมวลผล
            onPressed: (processing || _isNavigating)
                ? null
                : _simulateCardPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9C27B0),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(bool isComplete) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (processing) ...[
              const LinearProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8E24AA)),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: processing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Icon(isComplete
                            ? Icons.shopping_bag
                            : Icons.attach_money),
                    label: Text(
                      processing
                          ? 'กำลังประมวลผล...'
                          : isComplete
                              ? 'ยืนยันการซื้อ'
                              : 'ยอดเงินไม่เพียงพอ',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    // [FIX] เพิ่ม _isNavigating guard
                    onPressed: (isComplete && !processing && !_isNavigating)
                        ? _confirmPurchase
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isComplete ? const Color(0xFF4CAF50) : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('คืนเงิน'),
                  // [FIX] ป้องกันกด คืนเงิน ระหว่าง navigate
                  onPressed: (processing || _isNavigating)
                      ? null
                      : _refundMoney,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    side: const BorderSide(color: Color(0xFFFF5722)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void _insertMoney(int amount) {
    if (!widget.machine.isWorking || processing || _isNavigating) return;

    final success = widget.machine.insertMoney(amount);
    if (success) {
      _showMessage('ใส่เงิน $amount ฿ สำเร็จ');
    } else {
      _showMessage('ไม่สามารถรับเงิน $amount ฿ ได้');
    }
  }

  void _generateQRCode() {
    if (processing || _isNavigating) return; // [FIX] guard

    _qrTimer?.cancel(); // [FIX] cancel timer เก่าก่อนสร้างใหม่
    _safeSetState(() {
      showQRCode = true;
      _qrTimeLeft = 60;
    });

    _qrTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {          // [FIX] ตรวจ mounted ใน periodic callback
        timer.cancel();
        return;
      }
      _safeSetState(() => _qrTimeLeft--);

      if (_qrTimeLeft <= 0) {
        timer.cancel();
        _safeSetState(() {
          showQRCode = false;
        });
        _showMessage('QR Code หมดอายุ กรุณาสร้างใหม่',
            duration: const Duration(seconds: 3));
      }
    });

    // จำลองว่าธนาคารยืนยันหลัง 10 วินาที
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && showQRCode && !_isNavigating) {
        _simulateQRPayment();
      }
    });
  }

  Future<void> _simulateQRPayment() async {
    if (!mounted || !widget.machine.isWorking || processing || _isNavigating) return;

    // หยุด timer นับถอยหลังระหว่างรอ ป้องกัน QR หมดอายุกลางคัน
    _qrTimer?.cancel();

    _safeSetState(() => processing = true);
    _showMessage('กำลังรอการยืนยันจากธนาคาร...',
        duration: const Duration(seconds: 5));

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted || _isNavigating) return;

    final needed =
        (widget.product.price - widget.machine.balance).clamp(0, 99999).toInt();

    if (needed > 0) {
      widget.machine.insertMoney(needed);
    }

    _safeSetState(() {
      processing = false;
      showQRCode = false;
    });
    _showMessage('ชำระผ่าน QR Code สำเร็จ ✓');
  }

  Future<void> _simulateCardPayment() async {
    if (!widget.machine.isWorking || processing || _isNavigating) return;

    _safeSetState(() {
      processing = true;
      message = 'กำลังประมวลผลบัตร...';
    });
    _progressController.forward();

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return; // [FIX]

    final needed =
        (widget.product.price - widget.machine.balance).clamp(0, 99999).toInt();
    if (needed > 0) {
      widget.machine.insertMoney(needed);
      _showMessage('ชำระด้วยบัตรสำเร็จ +$needed ฿');
    } else {
      _showMessage('ยอดครบแล้ว');
    }

    _progressController.reset();
    _safeSetState(() => processing = false);
  }

  Future<void> _confirmPurchase() async {
    if (!widget.machine.isWorking || processing || _isNavigating) return;

    if (widget.machine.balance < widget.product.price) {
      _showMessage('ยอดเงินไม่เพียงพอ');
      return;
    }

    _safeSetState(() {
      processing = true;
      _isNavigating = true; // [FIX] ล็อกทันทีเพื่อป้องกัน double-tap
      message = 'กำลังทำรายการ...';
    });

    _progressController.forward();
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return; // [FIX]

    try {
      final purchaseResult = widget.machine.completePurchase(widget.product);
      // [FIX] reset state ก่อน navigate
      _progressController.reset();
      _safeSetState(() => processing = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => StatusScreen(purchaseResult: purchaseResult),
        ),
      );
    } catch (e) {
      _progressController.reset();
      _safeSetState(() {
        processing = false;
        _isNavigating = false; // [FIX] ปลดล็อกถ้าเกิด error
        message = 'เกิดข้อผิดพลาด: ${e.toString()}';
      });
    }
  }

  void _refundMoney() {
    if (processing || _isNavigating) return; // [FIX] guard

    final refundAmount = widget.machine.balance;
    if (refundAmount <= 0) return; // [FIX] ป้องกัน refund ค่า 0

    widget.machine.refund();
    _showMessage('คืนเงิน $refundAmount ฿ เรียบร้อยแล้ว',
        duration: const Duration(seconds: 3));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('คืนเงิน $refundAmount ฿ เรียบร้อยแล้ว'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.monetization_on;
      case 'qr':
        return Icons.qr_code;
      case 'card':
        return Icons.credit_card;
      default:
        return Icons.payment;
    }
  }
}