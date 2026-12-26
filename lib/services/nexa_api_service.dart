import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../data/courses_data.dart';
import '../models/course_model.dart';
import 'api_config.dart';

class CheckoutResult {
  final bool success;
  final String message;
  final String? orderCode;
  final String paymentMode;
  final String? paymentUrl;

  const CheckoutResult({
    required this.success,
    required this.message,
    this.orderCode,
    this.paymentMode = 'local',
    this.paymentUrl,
  });
}

class NexaApiService {
  NexaApiService._();

  static Future<void> syncAll() async {
    await fetchCourses();
    if (ApiConfig.token != null && ApiConfig.token!.isNotEmpty) {
      await Future.wait([
        fetchProfile(),
        fetchEnrollments(),
        fetchCart(),
        fetchConversations(),
      ]);
    }
  }

  static Future<void> fetchProfile() async {
    if (ApiConfig.token == null || ApiConfig.token!.isEmpty) return;
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/auth/me'),
            headers: ApiConfig.headers(),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final user = body['user'] as Map<String, dynamic>?;
      if (user == null) return;
      final name = (user['name'] as String?) ?? ApiConfig.userName;
      final phone = (user['phone'] as String?) ?? ApiConfig.userPhone;
      final email = (user['email'] as String?) ?? ApiConfig.userEmail;
      final avatar = user['avatar'] as String?;
      ApiConfig.userEmail = email;
      await ApiConfig.updateLocalProfile(
        name: name,
        phone: phone,
        avatarUrl: avatar,
      );
    } catch (e) {
      debugPrint('fetchProfile skipped: $e');
    }
  }

  static Future<bool> updateProfile({
    required String name,
    required String phone,
    String? avatarPath,
  }) async {
    await ApiConfig.updateLocalProfile(
      name: name,
      phone: phone,
      avatarPath: avatarPath,
    );
    if (ApiConfig.token == null || ApiConfig.token!.isEmpty) return true;
    try {
      if (avatarPath != null && avatarPath.isNotEmpty) {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
        );
        request.headers['Accept'] = 'application/json';
        request.headers['Authorization'] = 'Bearer ${ApiConfig.token}';
        request.fields['name'] = name;
        request.fields['phone'] = phone;
        request.files
            .add(await http.MultipartFile.fromPath('avatar', avatarPath));
        final streamed =
            await request.send().timeout(const Duration(seconds: 20));
        final rawBody = await streamed.stream.bytesToString();
        if (streamed.statusCode == 200) {
          final decoded = jsonDecode(rawBody) as Map<String, dynamic>;
          final user = decoded['user'] as Map<String, dynamic>?;
          final avatarUrl = user?['avatar'] as String?;
          await ApiConfig.updateLocalProfile(
            name: name,
            phone: phone,
            avatarPath: avatarPath,
            avatarUrl: avatarUrl,
          );
          return true;
        }
        return false;
      }

      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
            headers: ApiConfig.headers(),
            body: jsonEncode({
              'name': name,
              'phone': phone,
            }),
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('updateProfile skipped: $e');
      return false;
    }
  }

  static Future<void> fetchCourses() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/courses'),
            headers: ApiConfig.headers(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final rawList = (body['courses'] as List<dynamic>?) ?? [];

      final mapped = rawList
          .map((raw) => _mapBackendCourse(raw as Map<String, dynamic>))
          .toList();

      allCourses
        ..clear()
        ..addAll(mapped);
    } catch (e) {
      debugPrint('fetchCourses skipped: $e');
    }
  }

  static Future<CourseModel?> fetchCourseDetail(int backendId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/courses/$backendId'),
            headers: ApiConfig.headers(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final courseJson = body['course'] as Map<String, dynamic>?;
      if (courseJson == null) return null;

      final model = _mapBackendCourse(courseJson);
      final idx = allCourses.indexWhere((c) => c.backendId == backendId);
      if (idx >= 0) {
        allCourses[idx] = model;
      }
      return model;
    } catch (e) {
      debugPrint('fetchCourseDetail skipped: $e');
      return null;
    }
  }

  static Future<bool> submitReview({
    required int courseId,
    required int rating,
    String? comment,
  }) async {
    if (ApiConfig.token == null) return false;
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/courses/$courseId/reviews'),
            headers: ApiConfig.headers(),
            body: jsonEncode({
              'rating': rating,
              if (comment != null && comment.trim().isNotEmpty)
                'comment': comment.trim(),
            }),
          )
          .timeout(const Duration(seconds: 10));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  static Future<void> fetchEnrollments() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/enrollments'),
            headers: ApiConfig.headers(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final list = (body['enrollments'] as List<dynamic>?) ?? [];
      purchasedCourses.clear();
      for (final row in list) {
        final courseJson = (row as Map<String, dynamic>)['course'];
        if (courseJson is Map<String, dynamic>) {
          addPurchasedCourse(_mapBackendCourse(courseJson));
        }
      }
    } catch (e) {
      debugPrint('fetchEnrollments skipped: $e');
    }
  }

  static Future<void> fetchCart() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/cart'),
            headers: ApiConfig.headers(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final items = (body['items'] as List<dynamic>?) ?? [];
      cartCourses.clear();
      for (final row in items) {
        final courseJson = (row as Map<String, dynamic>)['course'];
        if (courseJson is Map<String, dynamic>) {
          addToCart(_mapBackendCourse(courseJson));
        }
      }
    } catch (e) {
      debugPrint('fetchCart skipped: $e');
    }
  }

  static Future<void> syncAddToCart(CourseModel course) async {
    addToCart(course);
    if (course.backendId == null || ApiConfig.token == null) return;
    try {
      await http.post(
        Uri.parse('${ApiConfig.baseUrl}/cart'),
        headers: ApiConfig.headers(),
        body: jsonEncode({'course_id': course.backendId}),
      );
    } catch (_) {}
  }

  static Future<void> syncRemoveFromCart(CourseModel course) async {
    removeFromCart(course);
    if (course.backendId == null || ApiConfig.token == null) return;
    try {
      await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/cart/${course.backendId}'),
        headers: ApiConfig.headers(),
      );
    } catch (_) {}
  }

  static Future<CheckoutResult> checkoutAndPay({
    CourseModel? singleCourse,
    required String paymentMethod,
  }) async {
    final targets = singleCourse != null
        ? [singleCourse]
        : List<CourseModel>.from(cartCourses);

    final backendCourseIds = targets
        .where((c) => c.backendId != null)
        .map((c) => c.backendId!)
        .toList();

    if (backendCourseIds.isEmpty || ApiConfig.token == null) {
      return const CheckoutResult(
        success: false,
        message: 'Harap login dan pilih kursus yang tersedia di server.',
      );
    }

    try {
      final res = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/orders/checkout'),
            headers: ApiConfig.headers(),
            body: jsonEncode({
              'course_ids': backendCourseIds,
              'payment_method': paymentMethod,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode != 200 && res.statusCode != 201) {
        return CheckoutResult(
          success: false,
          message: (body['message'] as String?) ?? 'Checkout gagal.',
        );
      }

      final order = body['order'] as Map<String, dynamic>;
      final orderCode = order['order_code'] as String;
      final paymentMode =
          (body['payment_mode'] as String?) ?? 'sandbox_fallback';
      final paymentUrl = body['payment_url'] as String?;

      if (paymentMode == 'midtrans' &&
          paymentUrl != null &&
          paymentUrl.isNotEmpty) {
        final uri = Uri.parse(paymentUrl);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return CheckoutResult(
          success: true,
          message: 'Silakan selesaikan pembayaran di Midtrans.',
          orderCode: orderCode,
          paymentMode: paymentMode,
          paymentUrl: paymentUrl,
        );
      }

      if (paymentMode == 'sandbox_fallback') {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/orders/$orderCode/simulate-pay'),
          headers: ApiConfig.headers(),
          body: jsonEncode({'payment_method': paymentMethod}),
        );
      }

      for (final c in targets) {
        addPurchasedCourse(c);
      }
      return CheckoutResult(
        success: true,
        message: 'Pembayaran berhasil diproses.',
        orderCode: orderCode,
        paymentMode: paymentMode,
      );
    } catch (e) {
      return CheckoutResult(
        success: false,
        message: 'Gagal memproses pembayaran ke server: $e',
      );
    }
  }

  static Future<String?> checkOrderStatus(String orderCode) async {
    if (ApiConfig.token == null) return null;
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/orders/$orderCode'),
        headers: ApiConfig.headers(),
      );
      if (res.statusCode != 200) return null;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final status =
          (body['order'] as Map<String, dynamic>)['payment_status'] as String?;
      if (status == 'paid') {
        await fetchEnrollments();
      }
      return status;
    } catch (_) {
      return null;
    }
  }

  static Future<void> fetchConversations() async {
    if (ApiConfig.token == null) return;
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/chats'),
        headers: ApiConfig.headers(),
      );
      if (res.statusCode != 200) return;
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (body['conversations'] as List<dynamic>?) ?? [];
      for (final item in list) {
        final conv = item as Map<String, dynamic>;
        final partner = conv['partner'] as Map<String, dynamic>?;
        if (partner == null) continue;
        addChatInstructor(
          name: (partner['name'] as String?) ?? 'Instruktur',
          message: conv['last_message'] as String?,
          partnerId: (partner['id'] as num?)?.toInt(),
        );
      }
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> fetchMessages(int partnerId) async {
    if (ApiConfig.token == null) return [];
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/chats/$partnerId'),
        headers: ApiConfig.headers(),
      );
      if (res.statusCode != 200) return [];
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return ((body['messages'] as List<dynamic>?) ?? [])
          .cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  static Future<bool> sendMessage({
    required int receiverId,
    required String message,
    int? courseId,
  }) async {
    if (ApiConfig.token == null) return false;
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/chats'),
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'receiver_id': receiverId,
          'course_id': courseId,
          'message': message,
        }),
      );
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  static CourseModel _mapBackendCourse(Map<String, dynamic> item) {
    final instructor = item['instructor'] as Map<String, dynamic>?;
    final category = item['category'] as Map<String, dynamic>?;
    final id = (item['id'] as num).toInt();
    final thumbUrl = item['thumbnail_url'] as String?;
    final rawReviews = (item['reviews'] as List<dynamic>?) ?? [];

    final reviews = rawReviews.map((r) {
      final rev = r as Map<String, dynamic>;
      final student = rev['student'] as Map<String, dynamic>?;
      return CourseReview(
        userName: (student?['name'] as String?) ?? 'Pelajar Nexa',
        rating: (rev['rating'] as num?)?.toDouble() ?? 5.0,
        comment: (rev['comment'] as String?) ?? '',
      );
    }).toList();

    return CourseModel(
      id: 'api_$id',
      backendId: id,
      instructorId: (item['instructor_id'] as num?)?.toInt() ??
          (instructor?['id'] as num?)?.toInt(),
      title: (item['title'] as String?) ?? 'Kursus Nexa',
      category: (category?['name'] as String?) ?? 'Pengembangan',
      tagline: ((item['description'] as String?) ?? '').split('\n').first,
      instructor: (instructor?['name'] as String?) ?? 'Instruktur Nexa',
      price: (item['price'] as num?)?.toInt() ?? 0,
      rating: (item['rating_avg'] as num?)?.toDouble() ?? 0.0,
      thumbnailAsset:
          (thumbUrl != null && thumbUrl.startsWith('assets/')) ? thumbUrl : '',
      thumbnailUrl: thumbUrl,
      materialUrl: item['material_url'] as String?,
      description: (item['description'] as String?) ?? '',
      reviews: reviews,
    );
  }
}
