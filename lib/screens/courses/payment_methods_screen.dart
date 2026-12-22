import 'package:flutter/material.dart';
import '../../data/courses_data.dart';
import '../../models/course_model.dart';
import '../../services/nexa_api_service.dart';
import 'purchase_loading_screen.dart';

class PaymentMethodsScreen extends StatefulWidget {
  final CourseModel? course;

  const PaymentMethodsScreen({super.key, this.course});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  static const Color primaryColor = Color(0xFF800E13);
  int _selectedIndex = 0;
  bool _isSubmitting = false;

  Future<void> _handleCheckout() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final methodType = _methods[_selectedIndex]['type'] as String;
    final res = await NexaApiService.checkoutAndPay(
      singleCourse: widget.course,
      paymentMethod: methodType,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message, style: const TextStyle(fontFamily: 'Poppins')),
          backgroundColor: const Color(0xFFB00020),
        ),
      );
      return;
    }

    if (res.paymentMode == 'midtrans' && res.orderCode != null) {
      final paid = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogCtx) => AlertDialog(
          title: const Text('Menunggu Pembayaran Midtrans',
              style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold, fontSize: 16)),
          content: Text(
            'Order ${res.orderCode} sudah dibuat. Setelah menyelesaikan pembayaran di Midtrans, tekan "Cek Status Pembayaran".',
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: const Text('Nanti', style: TextStyle(fontFamily: 'Poppins')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final status = await NexaApiService.checkOrderStatus(res.orderCode!);
                if (!dialogCtx.mounted) return;
                if (status == 'paid') {
                  Navigator.pop(dialogCtx, true);
                } else {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Status pembayaran saat ini: ${status ?? "pending"}',
                          style: const TextStyle(fontFamily: 'Poppins')),
                    ),
                  );
                }
              },
              child: const Text('Cek Status Pembayaran', style: TextStyle(fontFamily: 'Poppins')),
            ),
          ],
        ),
      );
      if (paid != true || !mounted) return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PurchaseLoadingScreen(course: widget.course),
      ),
    );
  }

  final List<Map<String, dynamic>> _methods = [
    {
      'name': 'Dana',
      'number': '0123456789',
      'type': 'dana',
    },
    {
      'name': 'ShopeePay',
      'number': '0123456789',
      'type': 'shopeepay',
    },
    {
      'name': 'Bank BRI',
      'number': '9836745679027680',
      'type': 'bri',
    },
    {
      'name': 'BSI',
      'number': '1992398392900287',
      'type': 'bsi',
    },
    {
      'name': 'Gopay',
      'number': '0123456789',
      'type': 'gopay',
    },
    {
      'name': 'OVO',
      'number': '0123456789',
      'type': 'ovo',
    },
  ];

  String _formattedCartTotal() {
    final total = cartCourses.fold<int>(0, (sum, item) => sum + item.price);
    final str = total.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp. ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final priceDisplay = widget.course != null
        ? widget.course!.formattedPrice
        : (cartCourses.isNotEmpty
            ? _formattedCartTotal()
            : 'Rp. ---.---');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Tombol Back
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black87),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Pembayaran',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Info Google Play
              const Text(
                'Google Play',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 18),

              // Kursus & Harga
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.course != null ? widget.course!.title : 'Nexa Course',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Nexa-Online Course',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF666666),
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    priceDisplay,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Daftar Semua Metode Pembayaran
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _methods.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 22),
                  itemBuilder: (context, index) {
                    final item = _methods[index];
                    final isSelected = _selectedIndex == index;

                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedIndex = index;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: isSelected ? const Color(0xFFFAF2F2) : Colors.transparent,
                        ),
                        child: Row(
                          children: [
                            // Icon Sesuai Tipe
                            _buildMethodIcon(item['type']),
                            const SizedBox(width: 16),
                            // Nama & Nomor Akun / Rekening
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'],
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      color: Colors.black87,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item['number'],
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Colors.grey.shade700,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: primaryColor,
                                size: 22,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Tombol: Beli dengan satu kali klik
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Beli dengan satu kali klik',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMethodIcon(String type) {
    if (type == 'dana') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          'assets/images/logo_dana.png',
          width: 46,
          height: 46,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF118EEA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'DANA',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        ),
      );
    } else if (type == 'shopeepay') {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFFEE4D2D),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 20),
            Text(
              'Pay',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 10,
                height: 1.0,
              ),
            ),
          ],
        ),
      );
    } else if (type == 'bri') {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF00529C),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text(
            'BRI',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: 0.5,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      );
    } else if (type == 'bsi') {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF00A39D),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'BSI',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: 0.5,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(width: 2),
              Icon(Icons.star, color: Color(0xFFFDB813), size: 10),
            ],
          ),
        ),
      );
    } else if (type == 'gopay') {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF00AED6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text(
            'gopay',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12.5,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      );
    } else if (type == 'ovo') {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF4C3494),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Text(
            'OVO',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 0.8,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      );
    } else {
      return Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.grey.shade400,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.payment, color: Colors.white),
      );
    }
  }
}
