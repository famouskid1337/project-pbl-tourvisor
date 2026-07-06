import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'sanctum_token';

  static final _googleSignIn = GoogleSignIn();
  static final _firebaseAuth = FirebaseAuth.instance;
  static final _dio = Dio(BaseOptions(baseUrl: 'http://10.0.2.2:8000/api/v1'));

  // Sign in dengan Google
  static Future<Map<String, dynamic>> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Sign in dibatalkan');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final idToken = await userCredential.user!.getIdToken();

    final response = await _dio.post(
      '/auth/google',
      data: {'idToken': idToken},
    );

    if (response.data['success'] == true) {
      await _storage.write(key: _tokenKey, value: response.data['token']);
      return response.data['user'];
    }

    throw Exception(response.data['message'] ?? 'Login gagal');
  }

  // Sign out
  static Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
    await _storage.delete(key: _tokenKey);
  }

  // Ambil token tersimpan
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Cek apakah sudah login
  static Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null;
  }
}
