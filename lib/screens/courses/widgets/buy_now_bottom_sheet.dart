import 'package:flutter/material.dart';
import '../../../data/courses_data.dart';
import '../../../models/course_model.dart';
import '../payment_methods_screen.dart';
import '../purchase_loading_screen.dart';

class BuyNowBottomSheet extends StatelessWidget {
  final CourseModel? course;

  const BuyNowBottomSheet({super.key, this.course});

  /// Menampilkan modal bottom sheet pembelian Google Play
  /// dengan animasi slide-up dari bawah ke atas (posisi bottom center),
  /// dan otomatis menutup dengan animasi slide-down saat klik di luar area modal.
  static Future<void> show(BuildContext context, {CourseModel? course}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => BuyNowBottomSheet(course: course),
    );
  }

  String _formatTotal(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp. $buffer';
  }

  @override
  Widget build(BuildContext context) {
    final cartTotal = cartCourses.fold<int>(0, (sum, item) => sum + item.price);
    final priceDisplay = course != null
        ? course!.formattedPrice
        : (cartCourses.isNotEmpty ? _formatTotal(cartTotal) : 'Rp. ---.---');

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),

            // 1. Header Google Play
            const Text(
              'Google Play',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.black,
                fontFamily: 'Poppins',
              ),
            ),

            const SizedBox(height: 26),

            // 2. Baris Item Course & Harga
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Nexa Course',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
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

            const SizedBox(height: 24),

            // 2.5 Link Lihat semua metode
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentMethodsScreen(course: course),
                  ),
                );
              },
              child: const Text(
                'Lihat semua metode',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 3. Baris Metode Pembayaran: Dana
            Row(
              children: [
                // Ikon Logo DANA dari aset
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/logo_dana.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 48,
                      height: 48,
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
                            fontSize: 12,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Info Akun Dana
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Dana',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '0123456789',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: Colors.black87,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 34),

            // 4. Tombol: Beli dengan satu kali klik
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  if (course != null) {
                    addPurchasedCourse(course!);
                  } else {
                    for (final item in List<CourseModel>.from(cartCourses)) {
                      addPurchasedCourse(item);
                    }
                  }
                  final navigator = Navigator.of(context);
                  navigator.pop(); // Tutup bottom sheet
                  navigator.push(
                    MaterialPageRoute(
                      builder: (_) => PurchaseLoadingScreen(course: course),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF800E13),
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

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
