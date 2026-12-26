import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Konfigurasi URL REST API Nexa Course (Laravel 9).
/// - Emulator Android ke localhost laptop: http://10.0.2.2:8000/api
/// - Jika sudah di-hosting: ganti ke https://domain-anda.my.id/api
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static const _kToken = 'nexa_student_token';
  static const _kUserId = 'nexa_student_user_id';
  static const _kUserName = 'nexa_student_name';
  static const _kUserEmail = 'nexa_student_email';
  static const _kUserPhone = 'nexa_student_phone';

  static String? token;
  static int? userId;
  static String userName = 'Pelajar';
  static String userEmail = '';
  static String userPhone = '';

  static Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString(_kToken);
    userId = prefs.getInt(_kUserId);
    userName = prefs.getString(_kUserName) ?? 'Pelajar';
    userEmail = prefs.getString(_kUserEmail) ?? '';
    userPhone = prefs.getString(_kUserPhone) ?? '';
  }

  static Future<void> saveSession({
    required String authToken,
    required int id,
    required String name,
    required String email,
  }) async {
    token = authToken;
    userId = id;
    userName = name;
    userEmail = email;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, authToken);
    await prefs.setInt(_kUserId, id);
    await prefs.setString(_kUserName, name);
    await prefs.setString(_kUserEmail, email);
  }

  static Future<void> clearSession() async {
    token = null;
    userId = null;
    userName = 'Pelajar';
    userEmail = '';
    userPhone = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUserId);
    await prefs.remove(_kUserName);
    await prefs.remove(_kUserEmail);
    await prefs.remove(_kUserPhone);
  }

  static Future<void> updateLocalProfile({
    required String name,
    required String phone,
  }) async {
    userName = name;
    userPhone = phone;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserName, name);
    await prefs.setString(_kUserPhone, phone);
  }

  static Map<String, String> headers({bool withAuth = true}) {
    final map = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withAuth && token != null && token!.isNotEmpty) {
      map['Authorization'] = 'Bearer $token';
    }
    return map;
  }

  static void showNotice(String message, {bool isError = false}) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: isError ? const Color(0xFFB00020) : const Color(0xFF800E13),
      ),
    );
  }
}
