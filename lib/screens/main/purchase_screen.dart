import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/courses_data.dart';
import '../../models/course_model.dart';
import '../../services/nexa_api_service.dart';
import '../../widgets/course_thumbnail.dart';
import '../courses/course_detail_screen.dart';
import '../courses/widgets/buy_now_bottom_sheet.dart';
import 'popular_courses_screen.dart';
import 'purchase_history_screen.dart';
import 'search_screen.dart';

class PurchaseScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const PurchaseScreen({super.key, this.onNavigateTab});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen>
    with SingleTickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF800E13);
  static const Color _pageBg = Color(0xFFF7F5F5);
  static const Color _textDark = Color(0xFF1F1F1F);
  static const Color _mutedText = Color(0xFF6B7280);

  late final AnimationController _checkoutBarController;
  late final Animation<Offset> _checkoutBarSlide;
  late final Animation<double> _checkoutBarFade;

  static const List<Map<String, String>> _popularBanners = [
    {
      'title': 'Les Privat Matematika',
      'author': 'Eduosmo',
      'category': 'Akademik',
      'price': '150000',
      'rating': '4.9',
      'image': 'assets/images/banner_kursus_matematika.png',
    },
    {
      'title': 'Kursus Kimia',
      'author': 'Kimia Mudah Paham',
      'category': 'Akademik',
      'price': '135000',
      'rating': '4.8',
      'image': 'assets/images/banner_kursus_kimia.png',
    },
    {
      'title': 'Kursus Bahasa Inggris',
      'author': 'Globe Speak',
      'category': 'Akademik',
      'price': '145000',
      'rating': '4.8',
      'image': 'assets/images/banner_kursus_inggris.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkoutBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    final curved = CurvedAnimation(
      parent: _checkoutBarController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _checkoutBarSlide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(curved);
    _checkoutBarFade = Tween<double>(begin: 0, end: 1).animate(curved);

    if (cartCourses.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && cartCourses.isNotEmpty) {
          _checkoutBarController.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _checkoutBarController.dispose();
    super.dispose();
  }

  void _syncCheckoutBarVisibility() {
    if (cartCourses.isNotEmpty) {
      _checkoutBarController.forward();
    } else {
      _checkoutBarController.reverse();
    }
  }

  String _formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp$buffer';
  }

  void _goToSearch() {
    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(1);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SearchScreen()),
      );
    }
  }

  void _openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PurchaseHistoryScreen(),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
        _syncCheckoutBarVisibility();
      }
    });
  }

  void _openPopularAll() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PopularCoursesScreen(
          onNavigateTab: widget.onNavigateTab,
        ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
        _syncCheckoutBarVisibility();
      }
    });
  }

  void _openCheckoutSheet() {
    if (cartCourses.isEmpty) return;
    BuyNowBottomSheet.show(context).then((_) {
      if (mounted) {
        setState(() {});
        _syncCheckoutBarVisibility();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    final topPadding = MediaQuery.of(context).padding.top;
    final hasCart = cartCourses.isNotEmpty;
    final totalPrice = cartCourses.fold<int>(0, (sum, c) => sum + c.price);

    return Scaffold(
      backgroundColor: _pageBg,
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: hasCart ? 112 : 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header Marun + Kartu Mengambang Riwayat Pembelian
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: double.infinity,
                        padding:
                            EdgeInsets.fromLTRB(20, topPadding + 16, 20, 62),
                        decoration: const BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(28),
                            bottomRight: Radius.circular(28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pembelian',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasCart
                                  ? '${cartCourses.length} kursus siap kamu pelajari'
                                  : 'Keranjangmu menunggu diisi',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: 0.9),
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsets.fromLTRB(20, topPadding + 86, 20, 0),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          elevation: 0,
                          child: InkWell(
                            onTap: _openHistory,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 14,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Riwayat Pembelian',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: _textDark,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Lihat transaksi sebelumnya',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: _mutedText,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: primaryColor,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 2. Seksi Keranjang
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Keranjang',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: !hasCart
                        ? Padding(
                            key: const ValueKey('empty_cart'),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 30,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 12,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'Keranjangmu masih kosong',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: _textDark,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Yuk, temukan kursus yang kamu suka',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _mutedText,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: _goToSearch,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                        vertical: 12,
                                      ),
                                      shape: const StadiumBorder(),
                                    ),
                                    child: const Text(
                                      'Cari kursus',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            key: const ValueKey('filled_cart'),
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: cartCourses.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) =>
                                _buildCartItem(cartCourses[index]),
                          ),
                  ),

                  const SizedBox(height: 28),

                  // 3. Seksi Sering Dibeli + Lihat semua
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sering Dibeli',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        InkWell(
                          onTap: _openPopularAll,
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              'Lihat semua',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Slider Kartu Kursus Sering Dibeli (MySQL atau aset bawaan)
                  SizedBox(
                    height: 196,
                    child: allCourses.isNotEmpty
                        ? ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: allCourses.take(5).length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final course = allCourses[index];
                              return _buildPopularCourseCard(
                                title: course.title,
                                instructor: course.instructor,
                                thumbnail: CourseThumbnail(
                                  thumbnailUrl: course.thumbnailUrl,
                                  thumbnailAsset: course.thumbnailAsset,
                                  width: 224,
                                  height: 112,
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CourseDetailScreen(course: course),
                                    ),
                                  ).then((_) {
                                    if (mounted) {
                                      setState(() {});
                                      _syncCheckoutBarVisibility();
                                    }
                                  });
                                },
                              );
                            },
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: _popularBanners.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final item = _popularBanners[index];
                              final course = findOrCreateCourse(
                                item,
                                item['category'] ?? 'Akademik',
                              );
                              return _buildPopularCourseCard(
                                title: item['title'] ?? course.title,
                                instructor: item['author'] ?? course.instructor,
                                thumbnail: Image.asset(
                                  item['image']!,
                                  width: 224,
                                  height: 112,
                                  fit: BoxFit.cover,
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CourseDetailScreen(course: course),
                                    ),
                                  ).then((_) {
                                    if (mounted) {
                                      setState(() {});
                                      _syncCheckoutBarVisibility();
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            // 4. Box Checkout Melayang dari Bawah dengan Animasi Halus
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SlideTransition(
                position: _checkoutBarSlide,
                child: FadeTransition(
                  opacity: _checkoutBarFade,
                  child: IgnorePointer(
                    ignoring: !hasCart,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 18,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total (${cartCourses.length} kursus)',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: _mutedText,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatRupiah(totalPrice),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: _textDark,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _openCheckoutSheet,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 14,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text(
                              'Beli Sekarang',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularCourseCard({
    required String title,
    required String instructor,
    required Widget thumbnail,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 224,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 224,
                height: 112,
                child: thumbnail,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      instructor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _mutedText,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widget Kartu Kursus di Keranjang (Aset, Judul, Pengajar, Rating, Harga, Hapus) ---
  Widget _buildCartItem(CourseModel course) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailScreen(course: course),
                ),
              ).then((_) {
                if (mounted) {
                  setState(() {});
                  _syncCheckoutBarVisibility();
                }
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CourseThumbnail(
                thumbnailUrl: course.thumbnailUrl,
                thumbnailAsset: course.thumbnailAsset,
                width: 96,
                height: 96,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseDetailScreen(course: course),
                      ),
                    ).then((_) {
                      if (mounted) {
                        setState(() {});
                        _syncCheckoutBarVisibility();
                      }
                    });
                  },
                  child: Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        course.instructor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _mutedText,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    const Text(
                      ' · ',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: _mutedText,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      course.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        _formatRupiah(course.price),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: primaryColor,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          NexaApiService.syncRemoveFromCart(course);
                        });
                        _syncCheckoutBarVisibility();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryColor,
                        side: const BorderSide(color: primaryColor, width: 1.1),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Hapus',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
