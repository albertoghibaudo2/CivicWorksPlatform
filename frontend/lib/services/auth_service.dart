import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  User? _currentUser;
  String? _token;
  final _storage = const FlutterSecureStorage();
  
  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAuthenticated => _currentUser != null;

  static String get baseUrl => kIsWeb ? 'http://localhost:8085/api/auth' : (dotenv.env['API_URL'] ?? 'http://localhost:8085/api/auth');

  AuthService() {
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    try {
      final token = await _storage.read(key: 'jwt_token');
      final userStr = await _storage.read(key: 'user_data');
      if (token != null && userStr != null) {
        _token = token;
        _currentUser = User.fromJson(jsonDecode(userStr));
        notifyListeners();
      }
    } catch (e) {
      // Secure storage unavailable (e.g. tests or unsupported platform) -> stay logged out.
      debugPrint("AuthService._tryAutoLogin falló: $e");
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password})
      );
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        _currentUser = User.fromJson(body['user']);
        _token = body['token'];
        
        await _storage.write(key: 'jwt_token', value: _token);
        await _storage.write(key: 'user_data', value: jsonEncode(body['user']));
        
        notifyListeners();
        return true;
      }
    } catch (e) { debugPrint("$e"); }
    return false;
  }

  Future<bool> register(Map<String, dynamic> data) async {
    try {
      final res = await http.post(
          Uri.parse('$baseUrl/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(data)
      );
      if (res.statusCode == 200) {
        // Registration successful. Token might be null if verification required.
        // We do NOT auto-login here because user needs to verify email.
        return true;
      } else {
         // Maybe print error body
         debugPrint("Register failed: ${res.body}");
      }
    } catch (e) { debugPrint("$e"); }
    return false;
  }
  
  Future<String> verifyEmail(String token) async {
    try {
      final res = await http.post(Uri.parse('$baseUrl/verify-email?token=$token'));
      return res.body; 
    } catch(e) { return "Error de conexión"; }
  }

  Future<String> forgotPassword(String email) async {
    try {
      final res = await http.post(Uri.parse('$baseUrl/forgot-password?email=$email'));
      return res.body; 
    } catch(e) { return "Error de conexión"; }
  }

  Future<String> resetPassword(String token, String newPassword) async {
    try {
      final res = await http.post(
          Uri.parse('$baseUrl/reset-password?token=$token'),
          body: newPassword // Assuming raw string body or JSON? Backend assumes Body is String or JSON?
          // Backend: @RequestBody String newPassword. Raw body is fine. 
          // But usually we send JSON or just string. Let's send raw string.
      );
      return res.body; 
    } catch(e) { return "Error de conexión"; }
  }
  
  Future<String> addTeamMember(String email) async {
    if(_currentUser == null) return "Error auth";
    final res = await http.post(Uri.parse('$baseUrl/${_currentUser!.id}/team?email=$email'));
    return res.body;
  }

  Future<List<User>> searchUsers(String query) async {
    if (query.length < 2) return [];
    try {
      final res = await http.get(Uri.parse('$baseUrl/search?query=$query'));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => User.fromJson(e)).toList();
      }
    } catch (e) { debugPrint("$e"); }
    return [];
  }
  
  Future<List<User>> getTeamMembers() async {
    if(_currentUser == null) return [];
    try {
      final res = await http.get(Uri.parse('$baseUrl/${_currentUser!.id}/team-details'));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => User.fromJson(e)).toList();
      }
    } catch (e) { debugPrint("$e"); }
    return [];
  }

  void logout() async {
    _currentUser = null;
    _token = null;
    await _storage.deleteAll();
    notifyListeners();
  }
}
