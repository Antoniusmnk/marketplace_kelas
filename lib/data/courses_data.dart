import '../models/course_model.dart';

/// Katalog kursus aktif yang disinkronkan dari database MySQL melalui REST API.
final List<CourseModel> allCourses = [];

CourseModel? getCourseById(String id) {
  try {
    return allCourses.firstWhere((c) => c.id == id);
  } catch (_) {
    return null;
  }
}

CourseModel findOrCreateCourse(Map<String, dynamic> item, String defaultCategory) {
  final title = (item['title'] ?? '').toString().trim();
  final normalizedTitle = title.toLowerCase().trim();

  return allCourses.firstWhere(
    (c) => c.title.toLowerCase().trim() == normalizedTitle,
    orElse: () {
      final rawPrice = item['price'] != null ? item['price'].toString() : '0';
      final cleanPrice = int.tryParse(rawPrice.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      final rawRating = item['rating'] != null ? double.tryParse(item['rating'].toString()) ?? 0.0 : 0.0;
      final author = (item['author'] ?? item['tutor'] ?? 'Instruktur Nexa').toString();
      final image = (item['image'] ?? item['thumbnail'] ?? '').toString();
      return CourseModel(
        id: title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_'),
        title: title,
        category: defaultCategory,
        tagline: 'Pelajari $title secara praktis dan aplikatif.',
        instructor: author,
        price: cleanPrice,
        rating: rawRating,
        thumbnailAsset: image.startsWith('assets/') ? image : '',
        thumbnailUrl: image.startsWith('http') ? image : null,
        description: 'Materi pembelajaran mengenai $title oleh $author.',
      );
    },
  );
}

// --- PURCHASE HISTORY STATE ---
final List<CourseModel> purchasedCourses = [];

void addPurchasedCourse(CourseModel course) {
  if (!purchasedCourses.any((c) =>
      c.id == course.id ||
      c.title.toLowerCase().trim() == course.title.toLowerCase().trim())) {
    purchasedCourses.insert(0, course);
  }
  removeFromCart(course);
}

// --- CART STATE ---
final List<CourseModel> cartCourses = [];

void addToCart(CourseModel course) {
  if (!cartCourses.any((c) =>
      c.id == course.id ||
      c.title.toLowerCase().trim() == course.title.toLowerCase().trim())) {
    cartCourses.add(course);
  }
}

void removeFromCart(CourseModel course) {
  cartCourses.removeWhere((c) =>
      c.id == course.id ||
      c.title.toLowerCase().trim() == course.title.toLowerCase().trim());
}

bool isCoursePurchased(String courseId, [String? courseTitle]) {
  return purchasedCourses.any((c) =>
      c.id == courseId ||
      (courseTitle != null &&
          c.title.toLowerCase().trim() == courseTitle.toLowerCase().trim()));
}

// --- CHAT INSTRUCTORS STATE ---
final List<Map<String, String>> chatInstructors = [];

String getInstructorAvatar(String name) {
  final n = name.toLowerCase();
  if (n.contains('riko')) return 'assets/images/avatar_riko.jpg';
  if (n.contains('maudy')) return 'assets/images/avatar_maudy.jpg';
  if (n.contains('greatmind')) return 'assets/images/avatar_greatmind.jpg';
  return 'assets/images/avatar_riko.jpg';
}

void addChatInstructor({
  required String name,
  String? avatar,
  String? message,
  String? userReply,
  int? partnerId,
}) {
  final cleanName = name.replaceFirst('Dibuat oleh ', '').trim();
  if (cleanName.isEmpty) return;
  final existingIdx = chatInstructors
      .indexWhere((i) => i['name']!.toLowerCase() == cleanName.toLowerCase());
  final entry = {
    'name': cleanName,
    'message': message ?? 'Halo, ada yang bisa saya bantu terkait kursus ini?',
    'avatar': avatar ?? getInstructorAvatar(cleanName),
    'user_reply': userReply ?? 'Halo kak, saya ingin bertanya tentang kursus ini.',
    if (partnerId != null) 'partner_id': partnerId.toString(),
  };
  if (existingIdx >= 0) {
    chatInstructors[existingIdx] = entry;
  } else {
    chatInstructors.add(entry);
  }
}

void clearSessionData() {
  purchasedCourses.clear();
  cartCourses.clear();
  chatInstructors.clear();
}
