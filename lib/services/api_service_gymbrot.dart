import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

typedef JsonMap = Map<String, dynamic>;
typedef StringMap = Map<String, String>;

class QuotaExceededException implements Exception {
  final String message;
  QuotaExceededException(this.message);
}

class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);
}

class ApiServiceGymbrot {
 static const String _envUrl = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_envUrl.isNotEmpty) return _envUrl;
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    return 'http://127.0.0.1:8000';
  }

  static const _tokenKey = 'gymbrot_jwt_token';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<StringMap> _authHeaders({bool isJson = true}) async {
    final token = await getToken();
    return {
      if (isJson) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<JsonMap> register({
    required String email,
    required String password,
    required String fullName,
    required bool acceptedTerms,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'full_name': fullName.trim(),
        'accepted_terms': acceptedTerms,
      }),
    );
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as JsonMap;
    if (res.statusCode == 201) {
      await saveToken(data['access_token'] as String);
      return data;
    }
    throw Exception(data['detail'] ?? 'Error al registrar usuario');
  }

  static Future<JsonMap> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as JsonMap;
    if (res.statusCode == 200) {
      await saveToken(data['access_token'] as String);
      return data;
    }
    throw Exception(data['detail'] ?? 'Credenciales incorrectas');
  }

  static Future<void> deleteAccount() async {
    final res = await http.delete(
      Uri.parse('$baseUrl/users/me'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) {
      await clearToken();
      return;
    }
    throw Exception('No se pudo eliminar la cuenta');
  }

  static Future<JsonMap> saveBiometrics({
    required double weightKg,
    required double heightCm,
    required int age,
    required String gender,
    required String goal,
    String activityLevel = 'moderate',
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/biometrics'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'weight_kg': weightKg,
        'height_cm': heightCm,
        'age': age,
        'gender': gender,
        'goal': goal,
        'activity_level': activityLevel,
      }),
    );
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as JsonMap;
    if (res.statusCode == 200) return data;
    throw Exception(data['detail'] ?? 'Error al guardar biometría');
  }

  static Future<JsonMap> analyzeMealImage(File imageFile) async {
    final token = await getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/meals/analyze'),
    );
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    try {
      final streamed = await request.send().timeout(const Duration(seconds: 65));
      final res = await http.Response.fromStream(streamed);
      final rawBody = utf8.decode(res.bodyBytes);

      JsonMap data = {};
      try {
        data = jsonDecode(rawBody) as JsonMap;
      } catch (_) {
        throw Exception(
          'Error del servidor (${res.statusCode}). Intenta de nuevo.',
        );
      }

      if (res.statusCode == 200) return data;
      if (res.statusCode == 403) {
        throw QuotaExceededException(
          data['detail'] ?? 'Límite diario de escaneos alcanzado',
        );
      }
      throw Exception(data['detail'] ?? 'Error al analizar la imagen');
    } on QuotaExceededException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('El servidor tardó demasiado en responder. Intenta de nuevo.');
      }
      rethrow;
    }
  }
  static Future<JsonMap> confirmMeal({
    required String dishName,
    required int baseCalories,
    required double portionMultiplier,
    required double proteinG,
    required double carbsG,
    required double fatG,
    String? coachTip,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/meals/confirm'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'dish_name': dishName,
        'base_calories': baseCalories,
        'portion_multiplier': portionMultiplier,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fat_g': fatG,
        'coach_tip': coachTip,
      }),
    );
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as JsonMap;
    if (res.statusCode == 201) return data;
    throw Exception(data['detail'] ?? 'Error al registrar comida');
  }

  static Future<JsonMap> undoMeal(int mealId) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/meals/$mealId'),
      headers: await _authHeaders(),
    );
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as JsonMap;
    if (res.statusCode == 200) return data;
    throw Exception(data['detail'] ?? 'Error al anular comida');
  }

  static Future<JsonMap> getTodayDashboard() async {
    final res = await http.get(
      Uri.parse('$baseUrl/dashboard/today'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 401) {
      await clearToken();
      throw UnauthorizedException('Sesión expirada');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as JsonMap;
    if (res.statusCode == 200) return data;
    throw Exception(data['detail'] ?? 'Error al cargar el dashboard');
  }
}