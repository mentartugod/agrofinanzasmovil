import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ── Emulador Android → 10.0.2.2
  // ── Dispositivo físico → IP local de tu PC (ej: 192.168.1.X)
  static const String baseUrl = 'http://192.168.101.12/api';

  // ══════════════════════════════════════════════
  //  TOKEN
  // ══════════════════════════════════════════════
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ══════════════════════════════════════════════
  //  USER EN MEMORIA
  // ══════════════════════════════════════════════
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_user', jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString('auth_user');
    if (str == null) return null;
    return jsonDecode(str);
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_user');
  }

  // ══════════════════════════════════════════════
  //  HEADERS
  // ══════════════════════════════════════════════
  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  // ══════════════════════════════════════════════
  //  AUTH
  // ══════════════════════════════════════════════

  /// Registro — devuelve { success, user_id, email }
  /// El backend requiere: name, email, password, password_confirmation, birth_date
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String birthDate,   // formato: "1995-04-20"
    String? phone,
    String? gender,              // "male" | "female" | "other"
    int? experienceYears,
  }) async {
    final body = {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'birth_date': birthDate,
      if (phone != null) 'phone': phone,
      if (gender != null) 'gender': gender,
      if (experienceYears != null) 'experience_years': experienceYears,
    };

    final res = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }

  /// Verificar código de 6 dígitos — devuelve { success, token, user }
  static Future<Map<String, dynamic>> verifyCode({
    required int userId,
    required String code,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/verify-code'),
      headers: await _headers(),
      body: jsonEncode({'user_id': userId, 'code': code}),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    // Si la verificación fue exitosa guardamos token y user
    if (data['success'] == true && data['token'] != null) {
      await saveToken(data['token']);
      if (data['user'] != null) await saveUser(Map<String, dynamic>.from(data['user']));
    }
    return data;
  }

  /// Reenviar código al correo
  static Future<Map<String, dynamic>> resendCode({required int userId}) async {
    final res = await http.post(
      Uri.parse('$baseUrl/resend-code'),
      headers: await _headers(),
      body: jsonEncode({'user_id': userId}),
    );
    return jsonDecode(res.body);
  }

  /// Login — devuelve { success, token, user }
  /// Si not_verified == true redirige a VerifyCode
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: await _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    if (data['success'] == true && data['token'] != null) {
      await saveToken(data['token']);
      if (data['user'] != null) await saveUser(Map<String, dynamic>.from(data['user']));
    }
    return data;
  }

  /// Logout — elimina el token del servidor y localmente
  static Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: await _headers(auth: true),
      );
    } catch (_) {}
    await clearToken();
    await clearUser();
  }

  // ══════════════════════════════════════════════
  //  PETICIONES GENÉRICAS (autenticadas)
  // ══════════════════════════════════════════════
  static Future<dynamic> get(String endpoint) async {
    final res = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: await _headers(auth: true),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: await _headers(auth: true),
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> put(
      String endpoint, Map<String, dynamic> body) async {
    final res = await http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: await _headers(auth: true),
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> delete(String endpoint) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/$endpoint'),
      headers: await _headers(auth: true),
    );
    return jsonDecode(res.body);
  }

  // ══════════════════════════════════════════════
  //  VERIFICAR SESIÓN ACTIVA
  // ══════════════════════════════════════════════
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}