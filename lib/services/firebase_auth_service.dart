import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import '../data/courses_data.dart';
import 'api_config.dart';

class AuthOperationResult {
  final bool success;
  final String message;

  const AuthOperationResult(this.success, this.message);
}

class FirebaseAuthService {
  FirebaseAuthService._();

  static const String _webClientId =
      '25115613459-4lst8dn0t4qiu61qko84ihdhnasqqo8a.apps.googleusercontent.com';

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await ApiConfig.loadSession();

    try {
      await Firebase.initializeApp();
      await GoogleSignIn.instance.initialize(serverClientId: _webClientId);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ?? 'Notifikasi Nexa';
        final body = message.notification?.body ?? '';
        if (body.isNotEmpty) {
          ApiConfig.showNotice('$title: $body');
        }
      });

      messaging.onTokenRefresh.listen((newToken) async {
        if (ApiConfig.token != null && ApiConfig.token!.isNotEmpty) {
          await _updateRemoteFcmToken(newToken);
        }
      });
    } catch (e) {
      debugPrint('Firebase init warning: $e');
    }
  }

  static Future<AuthOperationResult> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return const AuthOperationResult(false, 'Registrasi Firebase gagal.');
      }
      final fallbackName = email.trim().split('@').first;
      return await _syncWithBackend(
        firebaseUid: user.uid,
        email: user.email ?? email.trim(),
        name: (user.displayName?.trim().isNotEmpty ?? false)
            ? user.displayName!
            : _capitalize(fallbackName),
        avatar: user.photoURL,
      );
    } on FirebaseAuthException catch (e) {
      return AuthOperationResult(false, _mapFirebaseError(e));
    } catch (e) {
      return AuthOperationResult(false, 'Terjadi kesalahan: $e');
    }
  }

  static Future<AuthOperationResult> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return const AuthOperationResult(false, 'Login Firebase gagal.');
      }
      final fallbackName = email.trim().split('@').first;
      return await _syncWithBackend(
        firebaseUid: user.uid,
        email: user.email ?? email.trim(),
        name: (user.displayName?.trim().isNotEmpty ?? false)
            ? user.displayName!
            : _capitalize(fallbackName),
        avatar: user.photoURL,
      );
    } on FirebaseAuthException catch (e) {
      return AuthOperationResult(false, _mapFirebaseError(e));
    } catch (e) {
      return AuthOperationResult(false, 'Terjadi kesalahan: $e');
    }
  }

  static Future<AuthOperationResult> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        return const AuthOperationResult(false, 'Token Google tidak ditemukan.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCred.user;
      if (user == null) {
        return const AuthOperationResult(false, 'Login Google gagal.');
      }

      return await _syncWithBackend(
        firebaseUid: user.uid,
        email: user.email ?? googleUser.email,
        name: user.displayName ?? googleUser.displayName ?? 'Pelajar Nexa',
        avatar: user.photoURL ?? googleUser.photoUrl,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthOperationResult(false, 'Login Google dibatalkan.');
      }
      return AuthOperationResult(false, 'Google Sign-In gagal: ${e.description ?? e.code.name}');
    } on FirebaseAuthException catch (e) {
      return AuthOperationResult(false, _mapFirebaseError(e));
    } catch (e) {
      return AuthOperationResult(false, 'Gagal masuk dengan Google: $e');
    }
  }

  static Future<void> signOut() async {
    try {
      if (ApiConfig.token != null && ApiConfig.token!.isNotEmpty) {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/auth/logout'),
          headers: ApiConfig.headers(),
        ).timeout(const Duration(seconds: 5));
      }
    } catch (_) {}

    await ApiConfig.clearSession();
    clearSessionData();
    try {
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  static Future<AuthOperationResult> _syncWithBackend({
    required String firebaseUid,
    required String email,
    required String name,
    String? avatar,
  }) async {
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (_) {}

    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/firebase-sync'),
            headers: ApiConfig.headers(withAuth: false),
            body: jsonEncode({
              'firebase_uid': firebaseUid,
              'email': email,
              'name': name,
              'role': 'student',
              'fcm_token': fcmToken,
              'avatar': avatar,
            }),
          )
          .timeout(const Duration(seconds: 12));

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        final userMap = body['user'] as Map<String, dynamic>;
        await ApiConfig.saveSession(
          authToken: body['token'] as String,
          id: (userMap['id'] as num).toInt(),
          name: (userMap['name'] as String?) ?? name,
          email: (userMap['email'] as String?) ?? email,
        );
        return const AuthOperationResult(true, 'Berhasil masuk.');
      }

      // Role conflict (403) atau error validasi backend
      await FirebaseAuth.instance.signOut();
      return AuthOperationResult(
        false,
        (body['message'] as String?) ?? 'Sinkronisasi akun gagal.',
      );
    } catch (e) {
      return AuthOperationResult(
        false,
        'Gagal terhubung ke server backend (${ApiConfig.baseUrl}). Pastikan server Laravel menyala.',
      );
    }
  }

  static Future<void> _updateRemoteFcmToken(String fcmToken) async {
    try {
      await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/fcm-token'),
        headers: ApiConfig.headers(),
        body: jsonEncode({'fcm_token': fcmToken}),
      );
    } catch (_) {}
  }

  static String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi minimal 6 karakter.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      default:
        return e.message ?? 'Autentikasi Firebase gagal (${e.code}).';
    }
  }

  static String _capitalize(String raw) {
    if (raw.isEmpty) return 'Pelajar';
    return raw[0].toUpperCase() + raw.substring(1);
  }
}
