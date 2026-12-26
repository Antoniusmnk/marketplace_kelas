import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/courses_data.dart';
import '../../models/course_model.dart';
import '../../services/api_config.dart';
import '../../services/firebase_auth_service.dart';
import '../../services/nexa_api_service.dart';
import '../../widgets/course_thumbnail.dart';
import '../courses/course_detail_screen.dart';
import '../categories/category_list_screen.dart';
import '../categories/dynamic_category_screen.dart';
import '../account/account_screen.dart';
import 'course_screen.dart';
import 'chat_screen.dart';
import '../auth/login_screen.dart';
import 'notification_screen.dart';
import 'popular_courses_screen.dart';
import 'purchase_screen.dart';
import 'search_screen.dart';
import '../auth/splash_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentBottomIndex;
  static const Color primaryColor = Color(0xFF800E13);

  @override
  void initState() {
    super.initState();
    _currentBottomIndex = widget.initialIndex;
    NexaApiService.syncAll().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      _currentBottomIndex = widget.initialIndex;
    }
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

    Widget bodyContent;
    if (_currentBottomIndex == 1) {
      bodyContent = SearchScreen(
        onTabChange: (targetIndex) {
          setState(() {
            _currentBottomIndex = targetIndex;
          });
        },
      );
    } else if (_currentBottomIndex == 2) {
      bodyContent = const CourseScreen();
    } else if (_currentBottomIndex == 3) {
      bodyContent = PurchaseScreen(
        onNavigateTab: (targetIndex) {
          setState(() {
            _currentBottomIndex = targetIndex;
          });
        },
      );
    } else if (_currentBottomIndex == 4) {
      bodyContent = AccountScreen(
        onNavigateTab: (targetIndex) {
          setState(() {
            _currentBottomIndex = targetIndex;
          });
        },
        onLogout: () async {
          final navigator = Navigator.of(context);
          await FirebaseAuthService.signOut();
          if (!mounted) return;
          navigator.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const SplashScreen(
                nextScreen: LoginScreen(),
              ),
            ),
            (route) => false,
          );
        },
      );
    } else {
      bodyContent = SafeArea(
        top: false,
        child: Column(
          children: [
            // 1. Header Marun tetap fixed di atas
            _buildHeader(),

            // 2. Konten halaman yang dapat di-scroll (tarik ke bawah untuk refresh)
            Expanded(
              child: RefreshIndicator(
                color: primaryColor,
                onRefresh: () async {
                  await NexaApiService.syncAll();
                  if (mounted) setState(() {});
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Rekomendasi Untukmu (Horizontal Scrollable)
                    _buildSectionTitle('Rekomendasi Untukmu!'),
                    const SizedBox(height: 12),
                    _buildRecommendationBanners(),

                    const SizedBox(height: 24),

                    // Cari Pelajaran Favoritmu Disini
                    _buildSectionTitle('Cari Pelajaran Favoritmu Disini'),
                    const SizedBox(height: 12),
                    _buildSubjectGrid(),

                    const SizedBox(height: 24),

                    // Bagian Kategori
                    _buildCategorySection(),

                    const SizedBox(height: 24),

                    // Bagian Kursus Populer Terbaik (Horizontal Scrollable)
                    _buildPopularCoursesSection(),

                    const SizedBox(height: 48),
                  ],
                ),
              ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: bodyContent,
      // Bottom Navigation Bar
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // --- Header Marun ---
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 16,
        left: 20,
        right: 20,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: ApiConfig.profileRevision,
              builder: (context, _, _) {
                final avatarPath = ApiConfig.userAvatarPath;
                final avatarUrl = ApiConfig.userAvatarUrl;
                final hasFile =
                    avatarPath.isNotEmpty && File(avatarPath).existsSync();
                final hasUrl = avatarUrl.isNotEmpty;
                return Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: ClipOval(
                        child: hasFile
                            ? Image.file(File(avatarPath), fit: BoxFit.cover)
                            : hasUrl
                                ? Image.network(
                                    avatarUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Selamat datang, ${ApiConfig.userName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Image.asset(
                  'assets/images/icon_chat.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChatScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NotificationScreen(
                        onNavigateTab: (targetIndex) {
                          setState(() {
                            _currentBottomIndex = targetIndex;
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Judul Seksi ---
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  // --- Rekomendasi Banner (Scroll Horizontal dari MySQL) ---
  Widget _buildRecommendationBanners() {
    if (allCourses.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.menu_book_outlined, color: primaryColor, size: 30),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Belum ada kursus tersedia. Kursus yang di-upload Instruktur akan tampil di sini (tarik ke bawah untuk refresh).',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF666666)),
              ),
            ),
          ],
        ),
      );
    }

    final bannerCourses = allCourses.take(5).toList();

    return SizedBox(
      height: 152,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: bannerCourses.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final course = bannerCourses[index];
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailScreen(course: course),
                ),
              ).then((_) {
                if (mounted) setState(() {});
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: primaryColor,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CourseThumbnail(
                    thumbnailUrl: course.thumbnailUrl,
                    thumbnailAsset: course.thumbnailAsset,
                    width: 240,
                    height: 152,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${course.instructor} • ${course.price == 0 ? "Gratis" : course.formattedPrice}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Grid Pelajaran Favorit ---
  Widget _buildSubjectGrid() {
    final subjects = [
      {'name': 'Matematika', 'icon': 'assets/images/icon_matematika.png'},
      {'name': 'B. Indonesia', 'icon': 'assets/images/flag_indonesia.png'},
      {'name': 'Fisika', 'icon': 'assets/images/icon_fisika_v2.png'},
      {'name': 'B. inggris', 'icon': 'assets/images/flag_uk.png'},
      {'name': 'Kimia', 'icon': 'assets/images/icon_kimia.png'},
      {'name': 'Biologi', 'icon': 'assets/images/icon_biologi.png'},
      {'name': 'Lainnya', 'icon': 'assets/images/icon_lainnya.png'},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Baris 1: 4 Pelajaran
          Row(
            children: subjects
                .sublist(0, 4)
                .map((s) => Expanded(child: _buildSubjectItem(s)))
                .toList(),
          ),
          const SizedBox(height: 18),
          // Baris 2: 3 Pelajaran + Spacer
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              ...subjects.sublist(4, 7).map(
                    (s) => Expanded(
                      child: _buildSubjectItem(s),
                    ),
                  ),
              const Expanded(child: SizedBox()), // Ruang kosong agar sejajar
            ],
          ),
        ],
      ),
    );
  }

  void _onSubjectSelected(Map<String, String> subject, {bool fromBottomSheet = false}) {
    final name = (subject['name'] ?? '').trim();
    if (name == 'Lainnya') {
      _showOtherSubjectsBottomSheet();
      return;
    }

    if (fromBottomSheet) {
      Navigator.pop(context); // Tutup bottom sheet terlebih dahulu
    }

    final key = name.toLowerCase().replaceFirst('b. ', '');
    CourseModel? course;
    for (final c in allCourses) {
      if (c.title.toLowerCase().contains(key) ||
          c.description.toLowerCase().contains(key)) {
        course = c;
        break;
      }
    }

    if (course != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CourseDetailScreen(course: course!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kursus untuk $name belum tersedia.'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildSubjectItem(Map<String, String> subject, {bool isFromBottomSheet = false}) {
    return InkWell(
      onTap: () => _onSubjectSelected(subject, fromBottomSheet: isFromBottomSheet),
      borderRadius: BorderRadius.circular(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 38,
            width: 38,
            child: Image.asset(
              subject['icon']!,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subject['name']!,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // --- Bottom Sheet Pelajaran Lainnya ---
  void _showOtherSubjectsBottomSheet() {
    final mainSubjectsWithoutOther = [
      {'name': 'Matematika', 'icon': 'assets/images/icon_matematika.png'},
      {'name': 'B. Indonesia', 'icon': 'assets/images/flag_indonesia.png'},
      {'name': 'Fisika', 'icon': 'assets/images/icon_fisika_v2.png'},
      {'name': 'B. inggris', 'icon': 'assets/images/flag_uk.png'},
      {'name': 'Kimia', 'icon': 'assets/images/icon_kimia.png'},
      {'name': 'Biologi', 'icon': 'assets/images/icon_biologi.png'},
    ];

    final otherSubjects = [
      {'name': 'Ekonomi', 'icon': 'assets/images/icon_ekonomi.png'},
      {'name': 'Sosiologi', 'icon': 'assets/images/icon_sosiologi.png'},
      {'name': 'Geografi', 'icon': 'assets/images/icon_geografi.png'},
      {'name': 'PKN', 'icon': 'assets/images/icon_pkn.png'},
      {'name': 'Informatika', 'icon': 'assets/images/icon_informatika.png'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Kotak Atas: 6 Mata Pelajaran Utama (Tanpa tombol Lainnya)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    // Baris 1: Matematika, B. Indonesia, Fisika, B. Inggris
                    Row(
                      children: mainSubjectsWithoutOther
                          .sublist(0, 4)
                          .map((s) => Expanded(child: _buildSubjectItem(s, isFromBottomSheet: true)))
                          .toList(),
                    ),
                    const SizedBox(height: 18),
                    // Baris 2: Kimia, Biologi
                    Row(
                      children: [
                        Expanded(child: _buildSubjectItem(mainSubjectsWithoutOther[4], isFromBottomSheet: true)),
                        Expanded(child: _buildSubjectItem(mainSubjectsWithoutOther[5], isFromBottomSheet: true)),
                        const Expanded(child: SizedBox()),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 2. Judul: Pelajaran Lainnya
              const Text(
                'Pelajaran Lainnya',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 14),

              // 3. Kotak Bawah: 5 Mata Pelajaran Lainnya
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    // Baris 1: Ekonomi, Sosiologi, Geografi, PKN
                    Row(
                      children: otherSubjects
                          .sublist(0, 4)
                          .map((s) => Expanded(child: _buildSubjectItem(s, isFromBottomSheet: true)))
                          .toList(),
                    ),
                    const SizedBox(height: 18),
                    // Baris 2: Informatika
                    Row(
                      children: [
                        Expanded(child: _buildSubjectItem(otherSubjects[4], isFromBottomSheet: true)),
                        const Expanded(child: SizedBox()),
                        const Expanded(child: SizedBox()),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
            ),
          ),
        );
      },
    );
  }

  // --- Kategori Pill Chips (Hanya 2 baris, scroll ke samping) ---
  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kategori',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryListScreen(
                        onNavigateTab: (targetIndex) {
                          setState(() {
                            _currentBottomIndex = targetIndex;
                          });
                        },
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Hanya 2 baris dengan fungsi scroll ke samping
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris 1
              Row(
                children: [
                  _buildCategoryChip('Akademik'),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Pengembangan Pribadi'),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Pengembangan'),
                ],
              ),
              const SizedBox(height: 10),
              // Baris 2
              Row(
                children: [
                  _buildCategoryChip('Komputer & Jaringan'),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Produktivitas Kantor'),
                  const SizedBox(width: 8),
                  _buildCategoryChip('Industri Kreatif'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String title) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DynamicCategoryScreen(
              categoryName: title,
              onNavigateTab: (targetIndex) {
                setState(() {
                  _currentBottomIndex = targetIndex;
                });
              },
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black, width: 1.2),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  // --- Kursus Populer Terbaik (Scroll Horizontal dari MySQL) ---
  Widget _buildPopularCoursesSection() {
    final courses = List<CourseModel>.from(allCourses)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final displayed = courses.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      color: Colors.black87,
                    ),
                    children: [
                      TextSpan(text: 'Kursus '),
                      TextSpan(
                        text: 'Populer ',
                        style: TextStyle(color: primaryColor),
                      ),
                      TextSpan(text: 'Terbaik'),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PopularCoursesScreen(
                        onNavigateTab: (targetIndex) {
                          setState(() {
                            _currentBottomIndex = targetIndex;
                          });
                        },
                      ),
                    ),
                  );
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lainnya',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: primaryColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (displayed.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Belum ada kursus populer.',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF666666)),
            ),
          )
        else
          SizedBox(
            height: 185,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: displayed.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final course = displayed[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseDetailScreen(course: course),
                      ),
                    ).then((_) {
                      if (mounted) setState(() {});
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 145,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12)),
                          child: CourseThumbnail(
                            thumbnailUrl: course.thumbnailUrl,
                            thumbnailAsset: course.thumbnailAsset,
                            width: 145,
                            height: 75,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                course.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                course.instructor,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                course.price == 0
                                    ? 'Gratis'
                                    : course.formattedPrice,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // --- Bottom Navigation Bar ---
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentBottomIndex,
        onTap: (index) {
          setState(() {
            _currentBottomIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.black87,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontFamily: 'Poppins',
        ),
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_home.png',
              width: 22,
              height: 22,
              color: _currentBottomIndex == 0 ? primaryColor : Colors.black87,
            ),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_search.png',
              width: 22,
              height: 22,
              color: _currentBottomIndex == 1 ? primaryColor : Colors.black87,
            ),
            label: 'Cari',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_course.png',
              width: 22,
              height: 22,
              color: _currentBottomIndex == 2 ? primaryColor : Colors.black87,
            ),
            label: 'Kursus',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_cart.png',
              width: 22,
              height: 22,
              color: _currentBottomIndex == 3 ? primaryColor : Colors.black87,
            ),
            label: 'Pembelian',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/nav_profile.png',
              width: 22,
              height: 22,
              color: _currentBottomIndex == 4 ? primaryColor : Colors.black87,
            ),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
