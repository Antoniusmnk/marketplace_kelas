import 'package:flutter/foundation.dart';
import '../models/course_model.dart';

class CartService extends ChangeNotifier {
  static final CartService instance = CartService._internal();

  CartService._internal();

  final List<CourseModel> _cartItems = [];
  final List<CourseModel> _purchasedItems = [];
  final List<CourseModel> _myCourses = [];
  final List<CourseModel> _downloads = [];
  final List<CourseModel> _favorites = [];
  final List<CourseModel> _archives = [];

  List<CourseModel> get cartItems => List.unmodifiable(_cartItems);
  List<CourseModel> get purchasedItems => List.unmodifiable(_purchasedItems);
  List<CourseModel> get downloads => List.unmodifiable(_downloads);
  List<CourseModel> get favorites => List.unmodifiable(_favorites);
  List<CourseModel> get archives => List.unmodifiable(_archives);

  List<CourseModel> get myCourses {
    final combined = <CourseModel>[
      ..._myCourses,
      ..._purchasedItems,
      ..._downloads,
      ..._favorites,
      ..._archives,
    ];
    final unique = <String, CourseModel>{};
    for (final c in combined) {
      unique[c.id] = c;
    }
    return unique.values.toList();
  }

  bool isInCart(CourseModel course) {
    return _cartItems.any((item) => item.id == course.id);
  }

  bool isPurchased(CourseModel course) {
    return _purchasedItems.any((item) => item.id == course.id);
  }

  bool isEnrolled(CourseModel course) {
    return myCourses.any((item) => item.id == course.id);
  }

  bool isDownloaded(CourseModel course) {
    return _downloads.any((item) => item.id == course.id);
  }

  bool isFavorite(CourseModel course) {
    return _favorites.any((item) => item.id == course.id);
  }

  bool isArchived(CourseModel course) {
    return _archives.any((item) => item.id == course.id);
  }

  void toggleFavorite(CourseModel course) {
    if (isFavorite(course)) {
      _favorites.removeWhere((c) => c.id == course.id);
    } else {
      _favorites.add(course);
      addCourseToMyCourses(course);
    }
    notifyListeners();
  }

  void toggleDownload(CourseModel course) {
    if (isDownloaded(course)) {
      _downloads.removeWhere((c) => c.id == course.id);
    } else {
      _downloads.add(course);
      addCourseToMyCourses(course);
    }
    notifyListeners();
  }

  void toggleArchive(CourseModel course) {
    if (isArchived(course)) {
      _archives.removeWhere((c) => c.id == course.id);
    } else {
      _archives.add(course);
      addCourseToMyCourses(course);
    }
    notifyListeners();
  }

  void addCourseToMyCourses(CourseModel course) {
    if (!_myCourses.any((c) => c.id == course.id)) {
      _myCourses.add(course);
      notifyListeners();
    }
  }

  void removeCourseFromMyCourses(CourseModel course) {
    _myCourses.removeWhere((c) => c.id == course.id);
    _purchasedItems.removeWhere((c) => c.id == course.id);
    _downloads.removeWhere((c) => c.id == course.id);
    _favorites.removeWhere((c) => c.id == course.id);
    _archives.removeWhere((c) => c.id == course.id);
    notifyListeners();
  }

  void addToCart(CourseModel course) {
    if (!isInCart(course)) {
      _cartItems.add(course);
      notifyListeners();
    }
  }

  void removeFromCart(CourseModel course) {
    _cartItems.removeWhere((item) => item.id == course.id);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  void purchaseCourse(CourseModel course) {
    // Sesuai kebutuhan: saat membeli, produk juga tercatat di keranjang & kursus saya
    addToCart(course);
    addCourseToMyCourses(course);
    if (!isPurchased(course)) {
      _purchasedItems.add(course);
      notifyListeners();
    }
  }

  void purchaseAllCartItems() {
    for (final item in _cartItems) {
      addCourseToMyCourses(item);
      if (!isPurchased(item)) {
        _purchasedItems.add(item);
      }
    }
    notifyListeners();
  }

  int get totalPrice => _cartItems.fold(0, (sum, item) => sum + item.price);

  String get formattedTotalPrice {
    final str = totalPrice.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp. ${buffer.toString()}';
  }
}
